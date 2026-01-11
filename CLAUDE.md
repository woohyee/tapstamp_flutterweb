# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

---

## Project Overview

**TapandStamp Flutter Web** - NFC Stamp Loyalty System for B2B SaaS

This is the web-based version of TapandStamp, built with Flutter for web deployment. The project is a multi-tenant loyalty stamp system targeting businesses like laundries, cafes, salons, and retail stores in Canada.

### Business Context
- Currently operating in a laundry business
- Expanding to B2B SaaS model
- Target: MVP launch within 1 month
- Focus: Quick market entry with pilot merchants (2-3 locations)

### Tech Stack
- **Frontend**: Flutter Web
- **Backend**: Firebase Firestore, Firebase Functions
- **Language**: Dart (Flutter), TypeScript (Firebase Functions)
- **Deployment**: Firebase Hosting
- **Authentication**: Firebase Auth

---

## Architecture

### Multi-Tenancy Design
This system serves multiple merchants (tenants) from a single codebase:
- Each merchant has isolated data in Firestore
- Merchant-specific branding and settings
- Role-based access control (RBAC) for merchant staff and customers

### Data Structure
```
/merchants/{merchantId}
  - settings, branding, subscription info
/merchants/{merchantId}/customers/{customerId}
  - customer data (encrypted personal info)
/merchants/{merchantId}/stamps/{stampId}
  - stamp transaction records
/merchants/{merchantId}/rewards/{rewardId}
  - reward definitions and redemptions
```

### Security & Privacy (CRITICAL)
- **Personal data MUST be encrypted**: phone numbers, emails
- **Minimal data collection**: only collect what's absolutely necessary
- **Data isolation**: strict separation between merchants
- **Access logging**: audit trail for all personal data access
- **Right to deletion**: implement user data deletion capability

---

## Development Commands

### Flutter Web Development
```bash
# Install dependencies
flutter pub get

# Run development server
flutter run -d chrome

# Build for production
flutter build web

# Run tests
flutter test

# Run specific test file
flutter test test/path/to/test_file.dart

# Generate code (for build_runner, json_serializable, etc.)
flutter pub run build_runner build --delete-conflicting-outputs
```

### Firebase Functions (if exists in /functions)
```bash
cd functions

# Install dependencies
npm install

# Run emulator locally
firebase emulators:start

# Deploy functions
firebase deploy --only functions

# Deploy specific function
firebase deploy --only functions:functionName

# View logs
firebase functions:log
```

### Firebase Deployment
```bash
# Deploy all (hosting + functions)
firebase deploy

# Deploy only web hosting
firebase deploy --only hosting

# Test with emulators
firebase emulators:start
```

---

## Code Standards

### Language Usage
- **Code & Comments**: English only
- **UI Text**: English only (all buttons, labels, messages)
- **Variable/Function Names**: English with camelCase
- **Error Messages**: English

### Flutter/Dart Conventions
- Follow official Dart style guide
- Use immutable widgets where possible
- Implement proper state management (Provider, Riverpod, or Bloc)
- Mobile-first responsive design (375px - 768px optimization)

### Firebase Rules
- All Firestore security rules MUST enforce merchant data isolation
- Never expose personal data in API responses
- Implement proper authentication checks in all functions

### Privacy Checklist
Before any commit involving personal data:
- [ ] Personal info encrypted at rest
- [ ] No unnecessary data collection
- [ ] No personal info in logs
- [ ] API responses don't leak sensitive data
- [ ] Admin access is minimal and logged

---

## Project-Specific Notes

### NFC/QR Security
- Implement code signing/verification to prevent forgery
- Rate limiting on stamp redemption endpoints
- Validate NFC tag authenticity server-side

### Offline Support
- Design for PWA capabilities
- Cache critical data locally
- Handle graceful degradation when offline

### Mobile-First Design
- Primary target: mobile phones (most customers use mobile)
- Touch-friendly UI elements (min 44px tap targets)
- Fast loading on 3G/4G networks

### Subscription & Billing
- Track merchant subscription status in Firestore
- Implement grace period for payment failures
- Automatic feature gating based on subscription tier

---

## Firebase Configuration

### Environment Setup
- Development: Use Firebase emulator suite
- Production: Separate Firebase project for production
- Never commit `firebase-config.js` or API keys

### Required Firebase Services
- Firestore (primary database)
- Authentication (merchant & customer login)
- Cloud Functions (business logic)
- Hosting (Flutter web deployment)
- Cloud Storage (if handling images/files)

---

## Testing Strategy

### Unit Tests
- All business logic functions
- Data models and serialization
- Encryption/decryption utilities

### Widget Tests
- Critical UI components
- Form validation
- Navigation flows

### Integration Tests
- End-to-end user flows (stamp collection, redemption)
- Multi-merchant data isolation
- Authentication flows

---

## Deployment Workflow

1. **Local Development**: Use Firebase emulators
2. **Testing**: Run `flutter test` before commits
3. **Staging**: Deploy to staging Firebase project
4. **Production**: Deploy to production after pilot testing

### Pre-Deployment Checklist
- [ ] All tests passing
- [ ] No console errors or warnings
- [ ] Security rules tested and validated
- [ ] Personal data handling reviewed
- [ ] Mobile responsiveness verified
- [ ] Performance metrics acceptable (Lighthouse score)

---

## Critical Constraints

1. **Existing Service Stability**: Any changes must not affect the currently operating laundry service
2. **Security First**: Never compromise on data privacy or security
3. **Speed Over Perfection**: Launch MVP quickly, iterate based on feedback
4. **Simplicity**: Keep features minimal and intuitive

---

**Last Updated**: 2025-01-10
**Version**: 1.0.0
