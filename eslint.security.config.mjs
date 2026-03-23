// XAU Gold Trading Analysis - ESLint Security Configuration
// สร้างโดย: DevSecOps Team (วอลต์/ไพพ์)
// วันที่: 2026-03-24

import security from 'eslint-plugin-security';
import noSecrets from 'eslint-plugin-no-secrets';
import noSql from 'eslint-plugin-no-sql';

export default [
  {
    files: ['**/*.ts', '**/*.tsx', '**/*.js', '**/*.jsx', '**/*.mjs'],
    plugins: {
      security,
      'no-secrets': noSecrets,
      'no-sql': noSql,
    },
    rules: {
      // =====================================================
      // Security Plugin Rules (eslint-plugin-security)
      // =====================================================
      
      // Detects object injections that could lead to prototype pollution
      'security/detect-object-injection': 'error',
      
      // Detects non-literal regular expressions which could lead to ReDoS
      'security/detect-non-literal-regexp': 'error',
      
      // Detects unsafe regular expressions (exponential time)
      'security/detect-unsafe-regex': 'error',
      
      // Detects buffer read/write without assert
      'security/detect-buffer-noassert': 'error',
      
      // Detects eval() with expression
      'security/detect-eval-with-expression': 'error',
      
      // Detects CSRF vulnerabilities before method override
      'security/detect-no-csrf-before-method-override': 'error',
      
      // Detects non-literal filenames in fs calls (path traversal)
      'security/detect-non-literal-fs-filename': 'warn',
      
      // Detects non-literal require statements
      'security/detect-non-literal-require': 'warn',
      
      // Detects possible timing attacks (string comparison)
      'security/detect-possible-timing-attacks': 'warn',
      
      // Detects usage of insecure pseudoRandomBytes
      'security/detect-pseudoRandomBytes': 'error',
      
      // =====================================================
      // No Secrets Plugin Rules
      // =====================================================
      
      // Detects potential secrets in code
      'no-secrets/no-secrets': ['error', { 
        tolerance: 4.5,
        ignoreContent: [
          'http://',
          'https://',
          'localhost',
          'example.com',
        ]
      }],
      
      // =====================================================
      // No SQL Plugin Rules
      // =====================================================
      
      // Detects potential SQL injection vulnerabilities
      'no-sql/no-sql': 'error',
      
      // =====================================================
      // ESLint Built-in Security Rules
      // =====================================================
      
      // Disallow eval()
      'no-eval': 'error',
      
      // Disallow implied eval (setTimeout/setInterval with string)
      'no-implied-eval': 'error',
      
      // Disallow new Function()
      'no-new-func': 'error',
      
      // Disallow calling global object properties as functions
      'no-obj-calls': 'error',
      
      // Disallow script URLs
      'no-script-url': 'error',
      
      // Disallow use of __proto__
      'no-proto': 'error',
      
      // Disallow use of deprecated APIs
      'no-deprecated-api': 'warn',
      
      // =====================================================
      // Best Practice Rules
      // =====================================================
      
      // Require === and !==
      'eqeqeq': ['error', 'always'],
      
      // Disallow debugger statements
      'no-debugger': 'error',
      
      // Disallow console in production
      'no-console': process.env.NODE_ENV === 'production' ? 'warn' : 'off',
      
      // Disalert unused variables
      'no-unused-vars': ['error', { 
        argsIgnorePattern: '^_',
        varsIgnorePattern: '^_'
      }],
    },
    languageOptions: {
      ecmaVersion: 2022,
      sourceType: 'module',
      globals: {
        console: 'readonly',
        process: 'readonly',
        Buffer: 'readonly',
        __dirname: 'readonly',
        __filename: 'readonly',
        exports: 'writable',
        module: 'writable',
        require: 'readonly',
        global: 'readonly',
      },
    },
  },
  
  // Special rules for test files (more relaxed)
  {
    files: ['**/*.test.ts', '**/*.test.tsx', '**/*.spec.ts', '**/*.spec.tsx', '**/tests/**'],
    rules: {
      'no-console': 'off',
      'security/detect-non-literal-fs-filename': 'off',
      'no-secrets/no-secrets': 'off',
    },
  },
  
  // Special rules for config files
  {
    files: ['*.config.ts', '*.config.js', '*.config.mjs', 'vite.config.*', 'eslint.config.*'],
    rules: {
      'no-console': 'off',
      'security/detect-non-literal-require': 'off',
    },
  },
];
