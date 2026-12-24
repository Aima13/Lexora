const Case = require('../models/Case');
const Document = require('../models/Document');
const TimelineEvent = require('../models/TimelineEvent');
const AgentTask = require('../models/AgentTask');
const Fact = require('../models/Fact');
const geminiService = require('./geminiService');
const { retrieveRelevantLegalSources } = require('./legalRetrievalService');
const { recomputeCaseProgress } = require('./caseHelpers');
const { runCaseAnalysisPipeline } = require('./agentOrchestrator');

/**
 * Real Backend-Controlled Agentic Legal Assistant.
 * Uses Gemini to choose among permitted backend tools, executes them strictly
 * under the authenticated user's ownership scope, and returns a grounded answer
 * plus a transparent trace of every tool/agent step executed.
 */
async function runAssistantTurn({ user, message, history = [] }) {
  const userId = user._id;
  const toolTrace = [];

  // Always load lightweight snapshot of the user's real cases for grounding.
  const userCases = await Case.find({ userId })
    .sort({ updatedAt: -1 })
    .limit(10)
    .select('title category status disputeAmount currency progress missingQuestions analysis')
    .lean();

  const casesSummary = userCases.map((c) => ({
    id: c._id.toString(),
    title: c.title,
    category: c.category,
    status: c.status,
    amount: `${c.currency} ${c.disputeAmount || 0}`,
    progressPercent: c.progress?.percent || 0,
    nextAction: c.progress?.nextActionTitle || '',
    pendingMissingCount: (c.missingQuestions || []).filter((q) => q.status === 'pending').length,
  }));

  const safeMsg = geminiService.sanitizeUntrustedText(message, 1500);
  const safeHistory = (Array.isArray(history) ? history : [])
    .slice(-8)
    .map((h) => `${h.role === 'user' ? 'User' : 'Lexora'}: ${geminiService.sanitizeUntrustedText(h.content || '', 600)}`)
    .join('\n');

  // STEP 1: Planner Agent selects which permitted tool(s) to run.
  const planPrompt =
    `User: ${user.fullName}\n` +
    `User's current cases (${casesSummary.length}): ${JSON.stringify(casesSummary)}\n` +
    `Recent chat:\n${safeHistory || '(none)'}\n\n` +
    `Latest user message:\n"${safeMsg}"\n\n` +
    `Available permitted tools:\n` +
    `- list_cases: List all of the user's cases with progress and next steps.\n` +
    `- inspect_case: Inspect documents, timeline count, and missing items for one case (requires caseId from list above).\n` +
    `- search_legal_kb: Retrieve general Pakistan legal framework info (requires category: rental|payment|employment|contract|general, and query).\n` +
    `- create_case: ONLY if the user explicitly asks to create/start/open a new case right now (requires title, category, description, optional disputeAmount, otherPartyName).\n` +
    `- run_case_analysis: ONLY if the user explicitly asks to analyze/reconstruct/build timeline/check evidence for an existing case (requires caseId).\n` +
    `- none: General question about Lexora or greeting.\n\n` +
    `Choose 0 to 2 tools needed to answer accurately.`;

  const plan = await geminiService.generateStructuredJson({
    systemInstruction:
      'You are Lexora Agentic Planner. Decide which safe backend tools are needed to fulfill the user request. ' +
      'Never invent caseIds. Only use create_case or run_case_analysis if the user clearly asked to create or analyze a case.',
    userPrompt: planPrompt,
    schemaHint: `{
  "thought": "Brief 1-sentence plan",
  "tools": [
    {
      "name": "list_cases|inspect_case|search_legal_kb|create_case|run_case_analysis",
      "args": {}
    }
  ]
}`,
  });

  const plannedTools =
    plan.ok && Array.isArray(plan.data?.tools) ? plan.data.tools.slice(0, 2) : [];

  // Fallback keyword planner if Gemini is unavailable or returned no plan.
  if (!plan.ok) {
    const lower = safeMsg.toLowerCase();
    if (/\b(my cases|list|status|progress|overview)\b/.test(lower)) {
      plannedTools.push({ name: 'list_cases', args: {} });
    }
    if (/\b(law|act|ordinance|deposit|rent|contract|salary|legal|right|notice|pakistan)\b/.test(lower)) {
      const cat = /rent|deposit|landlord|tenant/.test(lower)
        ? 'rental'
        : /salary|job|employer/.test(lower)
        ? 'employment'
        : /payment|invoice|paid|unpaid/.test(lower)
        ? 'payment'
        : /contract|agreement/.test(lower)
        ? 'contract'
        : 'general';
      plannedTools.push({ name: 'search_legal_kb', args: { category: cat, query: safeMsg } });
    }
  }

  // STEP 2: Execute planned tools strictly within user ownership scope.
  const toolResults = [];
  let createdCaseId = null;

  for (const t of plannedTools) {
    const name = String(t?.name || '');
    const args = t?.args || {};

    try {
      if (name === 'list_cases') {
        toolTrace.push({
          tool: 'list_cases',
          label: 'Loaded your cases',
          status: 'done',
          detail: `${casesSummary.length} active case(s) found`,
        });
        toolResults.push({ tool: 'list_cases', data: casesSummary });
      } else if (name === 'inspect_case') {
        const targetId = args.caseId || (casesSummary[0] && casesSummary[0].id);
        const found = targetId
          ? await Case.findOne({ _id: targetId, userId }).lean()
          : null;
        if (!found) {
          toolTrace.push({
            tool: 'inspect_case',
            label: 'Case lookup',
            status: 'skipped',
            detail: 'No matching case found',
          });
        } else {
          const [docs, events, tasks] = await Promise.all([
            Document.find({ caseId: found._id, userId })
              .select('originalFileName documentCategory processingStatus')
              .lean(),
            TimelineEvent.countDocuments({ caseId: found._id, userId }),
            AgentTask.countDocuments({ caseId: found._id }),
          ]);
          toolTrace.push({
            tool: 'inspect_case',
            label: `Inspected "${found.title}"`,
            status: 'done',
            detail: `${docs.length} doc(s) · ${events} timeline event(s)`,
          });
          toolResults.push({
            tool: 'inspect_case',
            data: {
              id: found._id.toString(),
              title: found.title,
              category: found.category,
              status: found.status,
              amount: `${found.currency} ${found.disputeAmount || 0}`,
              documents: docs,
              timelineCount: events,
              agentTasksLogged: tasks,
              pendingMissing: (found.missingQuestions || [])
                .filter((q) => q.status === 'pending')
                .map((q) => q.question),
              conflicts: found.analysis?.conflicts || [],
            },
          });
        }
      } else if (name === 'search_legal_kb') {
        const cat = ['rental', 'payment', 'employment', 'contract', 'general'].includes(args.category)
          ? args.category
          : 'general';
        const kb = await retrieveRelevantLegalSources({
          category: cat,
          queryText: String(args.query || safeMsg),
          maxResults: 3,
        });
        toolTrace.push({
          tool: 'search_legal_kb',
          label: 'Searched Pakistan legal KB',
          status: 'done',
          detail: `${kb.sources.length} source framework(s) retrieved`,
        });
        toolResults.push({ tool: 'search_legal_kb', data: kb });
      } else if (name === 'create_case') {
        const title = String(args.title || '').trim().slice(0, 140);
        const category = ['rental', 'payment', 'employment', 'contract', 'other'].includes(args.category)
          ? args.category
          : 'other';
        const description = String(args.description || safeMsg).trim().slice(0, 2000);
        const amount = Number(args.disputeAmount || 0);
        if (title.length >= 3) {
          const parties = [{ name: user.fullName, role: 'Claimant', contact: user.email }];
          if (args.otherPartyName) {
            parties.push({ name: String(args.otherPartyName), role: 'Other party', contact: '' });
          }
          const newCase = await Case.create({
            userId,
            title,
            category,
            description,
            claimSummary: description.slice(0, 400),
            parties,
            disputeAmount: Number.isFinite(amount) && amount >= 0 ? amount : 0,
            currency: 'PKR',
            status: 'gathering_evidence',
          });
          await Fact.create({
            caseId: newCase._id,
            userId,
            description: description.slice(0, 400),
            factType: 'user_statement',
            sourceReferences: ['Created via Lexora AI Assistant'],
            verificationStatus: 'needs_verification',
          });
          await recomputeCaseProgress(newCase._id);
          createdCaseId = newCase._id.toString();
          toolTrace.push({
            tool: 'create_case',
            label: `Created case "${title}"`,
            status: 'done',
            detail: `Saved to database (${category})`,
          });
          toolResults.push({
            tool: 'create_case',
            data: { id: createdCaseId, title, category, disputeAmount: amount },
          });
        }
      } else if (name === 'run_case_analysis') {
        const targetId = args.caseId || (casesSummary[0] && casesSummary[0].id);
        const found = targetId
          ? await Case.findOne({ _id: targetId, userId })
          : null;
        if (found) {
          const pipe = await runCaseAnalysisPipeline(found._id);
          toolTrace.push({
            tool: 'run_case_analysis',
            label: `Ran agent pipeline on "${found.title}"`,
            status: 'done',
            detail: `Mode: ${pipe.aiMode}`,
          });
          toolResults.push({
            tool: 'run_case_analysis',
            data: {
              caseId: found._id.toString(),
              title: found.title,
              aiMode: pipe.aiMode,
              status: pipe.caseDoc?.status,
            },
          });
        }
      }
    } catch (err) {
      toolTrace.push({
        tool: name,
        label: name.replace(/_/g, ' '),
        status: 'failed',
        detail: err.message || 'Tool execution error',
      });
    }
  }

  // STEP 3: Grounded Synthesis Agent produces the final concise reply.
  const synth = await geminiService.generateStructuredJson({
    systemInstruction:
      'You are Lexora AI Legal Assistant — a calm, helpful, agentic case-preparation guide for Pakistan. ' +
      'Ground your answer STRICTLY in the tool results and user case data provided below. ' +
      'NEVER invent section numbers, case citations, court deadlines, or guarantee legal outcomes. ' +
      'Remind users gently when something needs verification by a qualified lawyer. ' +
      'Keep replies clear, structured, and easy to read on a mobile screen (short paragraphs or bullet points).',
    userPrompt:
      `User: ${user.fullName}\n` +
      `Question: "${safeMsg}"\n` +
      `Known cases snapshot: ${JSON.stringify(casesSummary)}\n` +
      `Tool execution results: ${JSON.stringify(toolResults)}`,
    schemaHint: `{
  "reply": "Clear, helpful, grounded answer for the user (plain text, concise bullets allowed)",
  "suggestedPrompts": ["2-3 short follow-up questions the user might tap next"]
}`,
  });

  if (synth.ok && synth.data?.reply) {
    return {
      reply: String(synth.data.reply),
      suggestedPrompts: Array.isArray(synth.data.suggestedPrompts)
        ? synth.data.suggestedPrompts.slice(0, 3).map(String)
        : [],
      toolsExecuted: toolTrace,
      createdCaseId,
      aiMode: 'gemini',
      thought: plan.data?.thought || '',
    };
  }

  // Honest fallback response when Gemini isn't available
  let fallbackReply =
    `Hi ${user.firstName || user.fullName}! I can help you track your cases, search general Pakistan legal frameworks, create a new case draft, or run your AI analysis pipeline.\n\n` +
    `You currently have ${casesSummary.length} case(s) saved.`;
  if (casesSummary.length > 0) {
    fallbackReply +=
      '\n' +
      casesSummary
        .slice(0, 3)
        .map((c) => `• ${c.title} — ${c.status.replace(/_/g, ' ')} (${c.progressPercent}%)`)
        .join('\n');
  }
  return {
    reply: fallbackReply,
    suggestedPrompts: [
      'What are my active cases?',
      'What does Pakistan law say about rental deposits?',
      'How do I prepare for a lawyer?',
    ],
    toolsExecuted: toolTrace,
    createdCaseId,
    aiMode: synth.aiMode === 'unconfigured' ? 'unconfigured' : 'rule_based_fallback',
    thought: '',
  };
}

module.exports = { runAssistantTurn };
