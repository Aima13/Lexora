const fs = require('fs');
const pdfParse = require('pdf-parse');
const geminiService = require('./geminiService');

async function extractTextFromFile({ filePath, fileType, mimeType }) {
  if (!fs.existsSync(filePath)) {
    throw new Error('Uploaded file could not be found on disk.');
  }

  if (fileType === 'text') {
    const text = fs.readFileSync(filePath, 'utf8');
    return { text: text.trim(), method: 'plain_text' };
  }

  if (fileType === 'pdf') {
    const buffer = fs.readFileSync(filePath);
    const parsed = await pdfParse(buffer);
    const text = (parsed.text || '').trim();
    if (text.length >= 20) {
      return { text, method: 'pdf_text', pages: parsed.numpages || 1 };
    }
    return {
      text,
      method: 'pdf_text',
      pages: parsed.numpages || 1,
      warning:
        'Very little embedded text was found in this PDF. It may be a scanned image PDF.',
    };
  }

  if (fileType === 'image') {
    const buffer = fs.readFileSync(filePath);

    // Prefer Gemini Vision OCR when configured (fast, accurate on WhatsApp screenshots & receipts).
    if (geminiService.isConfigured()) {
      const vision = await geminiService.analyzeImageWithVision({
        buffer,
        mimeType,
        prompt:
          'Transcribe all visible text from this legal dispute document, receipt, or screenshot verbatim. Include dates, amounts, names, and message timestamps if visible. Do NOT guess unreadable text.',
      });
      if (vision.ok && vision.text.trim().length > 0) {
        return { text: vision.text.trim(), method: 'gemini_vision' };
      }
    }

    // Local OCR fallback via Tesseract.js
    try {
      const Tesseract = require('tesseract.js');
      const result = await Tesseract.recognize(filePath, 'eng', {
        logger: () => {},
      });
      const text = (result?.data?.text || '').trim();
      return {
        text,
        method: 'tesseract_ocr',
        warning:
          text.length < 10
            ? 'Low OCR text detected. Check image clarity or upload a clearer photo.'
            : undefined,
      };
    } catch (err) {
      return {
        text: '',
        method: 'none',
        warning: `OCR failed: ${err.message}`,
      };
    }
  }

  return {
    text: '',
    method: 'none',
    warning: 'Unsupported file format for automatic text extraction.',
  };
}

module.exports = { extractTextFromFile };
