const mongoose = require('mongoose');

const userSchema = new mongoose.Schema(
  {
    fullName: {
      type: String,
      required: true,
      trim: true,
      maxlength: 120,
    },
    email: {
      type: String,
      required: true,
      unique: true,
      lowercase: true,
      trim: true,
      index: true,
    },
    passwordHash: {
      type: String,
      required: true,
      select: false,
    },
    role: {
      type: String,
      enum: ['user', 'lawyer', 'admin'],
      default: 'user',
    },
    language: {
      type: String,
      enum: ['English', 'Urdu'],
      default: 'English',
    },
    phone: {
      type: String,
      trim: true,
      default: '',
      maxlength: 30,
    },
    city: {
      type: String,
      trim: true,
      default: '',
      maxlength: 60,
    },
    accountType: {
      type: String,
      enum: ['individual', 'small_business'],
      default: 'individual',
    },
    notificationsEnabled: {
      type: Boolean,
      default: true,
    },
    isDemoAccount: {
      type: Boolean,
      default: false,
    },
    subscription: {
      plan: {
        type: String,
        enum: ['free', 'premium', 'lawyer'],
        default: 'free',
      },
      status: {
        type: String,
        enum: ['active', 'cancelled', 'expired'],
        default: 'active',
      },
      extraDocumentCredits: {
        type: Number,
        default: 0,
      },
      startedAt: {
        type: Date,
        default: Date.now,
      },
      expiresAt: {
        type: Date,
        default: null,
      },
      isSandbox: {
        type: Boolean,
        default: true,
      },
    },
  },
  { timestamps: true }
);

userSchema.methods.toSafeJSON = function () {
  return {
    userId: this._id.toString(),
    id: this._id.toString(),
    fullName: this.fullName,
    email: this.email,
    role: this.role,
    language: this.language,
    phone: this.phone || '',
    city: this.city || '',
    accountType: this.accountType || 'individual',
    notificationsEnabled: this.notificationsEnabled,
    isDemoAccount: this.isDemoAccount,
    subscription: this.subscription,
    createdAt: this.createdAt,
    updatedAt: this.updatedAt,
  };
};

module.exports = mongoose.model('User', userSchema);
