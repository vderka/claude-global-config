---
name: cgc-design-system
description: Cross-project design-system architecture, visual consistency, reusable UI components, design tokens, application shells and role-aware interface patterns.
metadata:
  owner: CGC
  package: claude-global-config
---

# Design System Standards

## 1. First inspect, then reuse
- Inspect the existing project structure, templates, stylesheets, component library, assets, design tokens and build pipeline before creating or changing UI.
- Identify the actual framework, runtime and conventions. Do not impose a framework, folder layout or dependency that the project does not need.
- Treat existing shared components and styles as the default source of truth.
- Extend an existing abstraction when appropriate; do not create a parallel component, token set or styling system.
- For a new project, establish a small, documented and coherent design system before implementing many screens.

## 2. Single source of truth
- Centralize design tokens: semantic colors, typography, spacing scale, sizing, borders, radii, shadows, layering/z-index, transitions and breakpoints.
- Prefer semantic tokens (for example, surface, text, muted, primary, danger, success, focus) over scattered literal values.
- Keep global styles, component styles and page-specific styles clearly separated.
- Avoid duplicated declarations, arbitrary one-off values, broad overrides and excessive selector specificity.
- Use the project's existing theme mechanism. If none exists, choose the simplest mechanism supported by its stack (for example CSS custom properties).
- Keep branding and theme variants configurable without duplicating whole stylesheets.

## 3. Reusable components and templates
- Reuse shared layouts, navigation, headers, sidebars, footers, buttons, form controls, tables, pagination, alerts, badges, dialogs, dropdowns, tabs, cards and empty/loading/error states.
- Keep components focused, composable and configurable through explicit properties or parameters.
- Separate reusable components from page composition and business logic.
- Do not copy markup or styles between pages when a shared component or template is appropriate.
- Before adding a component, search the project for an existing equivalent and follow its API and conventions.
- Avoid creating abstractions for a single trivial use unless consistency or expected reuse justifies them.

## 4. Application shells and role-aware navigation
- Use a consistent application shell across authenticated pages: navigation, page title/breadcrumbs, content area, feedback messages and responsive behavior.
- Keep public, authentication and authenticated layouts distinct where their needs differ, while reusing common visual primitives.
- Build navigation from the application's actual route and permission model where available.
- Hide or disable actions in the UI when the current user lacks permission, but never treat UI visibility as an authorization control.
- Handle loading, empty, forbidden, not-found, expired-session and server-error states consistently.
- Do not expose confidential data in navigation labels, client state, HTML attributes or hidden DOM elements.

## 5. Authentication and authorization UX
- Treat login, logout, registration/invitation, password reset, password change, MFA/2FA, SSO and session-expiry flows as first-class shared patterns when the application needs them.
- Reuse consistent form fields, validation messages, password visibility controls, MFA prompts, recovery flows and success/error feedback.
- Do not reveal whether an account exists during login, registration or password recovery unless the product explicitly requires a safe, reviewed behavior.
- Do not store passwords, access tokens, session identifiers or secrets in localStorage, sessionStorage, URLs, analytics events or frontend logs.
- Make authentication state transitions explicit: loading, authenticated, unauthenticated, reauthentication required and session expired.
- Frontend route guards and hidden controls improve usability only; the backend must independently authenticate every protected request and authorize every sensitive operation.
- Keep role names and permission labels consistent with the backend domain model. Do not invent a separate frontend-only role hierarchy.

## 6. Accessibility, responsive behavior and localization
- Use semantic HTML, labels, keyboard support, visible focus, sufficient contrast and appropriate accessible names.
- Ensure dialogs, menus and dynamic updates have predictable focus behavior and accessible announcements.
- Design for mobile, tablet and desktop; do not rely on hover as the only interaction.
- Respect reduced-motion preferences and avoid motion that interferes with use.
- Preserve project locale, UTF-8, translation conventions, date/number/currency formatting and established terminology.

## 7. Framework and dependency discipline
- Follow the `cgc-frontend` skill for framework-specific implementation and version compatibility.
- Use Bootstrap only when the project requirements call for it. Inspect the project's installed version and preserve compatibility unless an upgrade is requested.
- Prefer existing project dependencies and native platform features. Do not add a UI framework or component library without a clear benefit.
- Keep third-party assets and fonts centralized; do not add page-specific CDN references when a shared asset pipeline exists.

## 8. Verification and maintenance
- Check that shared components render consistently across representative pages and user roles.
- Verify responsive layouts, keyboard operation, contrast, focus states, validation and loading/error/empty states.
- Check for duplicated styles, unused tokens, conflicting overrides and unnecessary dependencies.
- Run the project's relevant linting, tests and build checks; report what was actually run.
- When changing a shared token or component, assess its impact on all consumers and avoid unrelated visual regressions.

## Core rule
One application should feel like one product. Reuse its design tokens, components, templates and authorization model. Extend the shared system instead of inventing a new visual or interaction pattern on every page.
