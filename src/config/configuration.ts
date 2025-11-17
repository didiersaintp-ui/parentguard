export default () => ({
  port: parseInt(process.env.PORT || '3000', 10),
  nodeEnv: process.env.NODE_ENV || 'development',
  apiPrefix: process.env.API_PREFIX || 'api/v1',

  database: {
    url: process.env.DATABASE_URL,
  },

  redis: {
    host: process.env.REDIS_HOST || 'localhost',
    port: parseInt(process.env.REDIS_PORT || '6379', 10),
    password: process.env.REDIS_PASSWORD,
    db: parseInt(process.env.REDIS_DB || '0', 10),
  },

  jwt: {
    secret: process.env.JWT_SECRET || 'your-secret-key',
    expiresIn: process.env.JWT_EXPIRATION || '15m',
    refreshSecret: process.env.JWT_REFRESH_SECRET || 'your-refresh-secret',
    refreshExpiresIn: process.env.JWT_REFRESH_EXPIRATION || '7d',
  },

  oauth: {
    google: {
      clientId: process.env.GOOGLE_CLIENT_ID,
      clientSecret: process.env.GOOGLE_CLIENT_SECRET,
      callbackUrl: process.env.GOOGLE_CALLBACK_URL,
    },
    apple: {
      clientId: process.env.APPLE_CLIENT_ID,
      teamId: process.env.APPLE_TEAM_ID,
      keyId: process.env.APPLE_KEY_ID,
      privateKey: process.env.APPLE_PRIVATE_KEY,
      callbackUrl: process.env.APPLE_CALLBACK_URL,
    },
  },

  email: {
    sendgridApiKey: process.env.SENDGRID_API_KEY,
    from: process.env.EMAIL_FROM || 'noreply@parentguard.com',
    fromName: process.env.EMAIL_FROM_NAME || 'ParentGuard',
  },

  stripe: {
    apiKey: process.env.STRIPE_API_KEY,
    webhookSecret: process.env.STRIPE_WEBHOOK_SECRET,
    priceIds: {
      free: process.env.STRIPE_PRICE_ID_FREE,
      premium: process.env.STRIPE_PRICE_ID_PREMIUM,
      family: process.env.STRIPE_PRICE_ID_FAMILY,
    },
  },

  firebase: {
    projectId: process.env.FCM_PROJECT_ID,
    privateKey: process.env.FCM_PRIVATE_KEY,
    clientEmail: process.env.FCM_CLIENT_EMAIL,
  },

  apns: {
    keyId: process.env.APNS_KEY_ID,
    teamId: process.env.APNS_TEAM_ID,
    privateKey: process.env.APNS_PRIVATE_KEY,
    production: process.env.APNS_PRODUCTION === 'true',
  },

  knox: {
    licenseKey: process.env.KNOX_LICENSE_KEY,
    apiKey: process.env.KNOX_API_KEY,
    secretKey: process.env.KNOX_SECRET_KEY,
  },

  dns: {
    blocklistUpdateCron: process.env.DNS_BLOCKLIST_UPDATE_CRON || '0 2 * * *',
    cacheTtl: parseInt(process.env.DNS_CACHE_TTL || '3600', 10),
    upstreamServers:
      process.env.DNS_UPSTREAM_SERVERS?.split(',') || ['1.1.1.1', '8.8.8.8'],
  },

  rateLimit: {
    ttl: parseInt(process.env.RATE_LIMIT_TTL || '60', 10),
    max: parseInt(process.env.RATE_LIMIT_MAX || '100', 10),
  },

  security: {
    bcryptRounds: parseInt(process.env.BCRYPT_ROUNDS || '10', 10),
    otpWindow: parseInt(process.env.OTP_WINDOW || '1', 10),
    passwordResetExpiry: parseInt(process.env.PASSWORD_RESET_EXPIRY || '3600', 10),
    emailVerificationExpiry: parseInt(
      process.env.EMAIL_VERIFICATION_EXPIRY || '86400',
      10,
    ),
  },

  dataRetention: {
    telemetryDays: parseInt(process.env.TELEMETRY_RETENTION_DAYS || '90', 10),
    auditLogDays: parseInt(process.env.AUDIT_LOG_RETENTION_DAYS || '365', 10),
    locationHistoryDays: parseInt(process.env.LOCATION_HISTORY_RETENTION_DAYS || '30', 10),
  },

  cors: {
    origin: process.env.CORS_ORIGIN?.split(',') || '*',
    credentials: process.env.CORS_CREDENTIALS === 'true',
  },

  app: {
    frontendUrl: process.env.FRONTEND_URL || 'http://localhost:3001',
    deepLinkScheme: process.env.DEEP_LINK_SCHEME || 'parentguard://',
  },

  monitoring: {
    enableMetrics: process.env.ENABLE_METRICS === 'true',
    metricsPort: parseInt(process.env.METRICS_PORT || '9090', 10),
  },

  logging: {
    level: process.env.LOG_LEVEL || 'info',
    format: process.env.LOG_FORMAT || 'json',
  },
});
