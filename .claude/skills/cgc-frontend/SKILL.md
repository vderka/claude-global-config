---
name: cgc-frontend
description: Frontend implementation and review standards for semantic HTML, JavaScript, the project's existing UI framework, CSS, accessible components, forms, client-side validation and asynchronous browser interactions.
metadata:
  owner: CGC
  package: claude-global-config
---

# Frontend Development Standards

## 1. Engineering principles
- Inspect existing layouts, assets, components, dependencies and design conventions before modifying the UI.
- Preserve the application's established architecture and visual language.
- Prefer small, maintainable changes over broad rewrites.
- Reuse existing components and utilities; avoid duplicate implementations.
- Do not introduce a new framework or dependency without a clear requirement.
- Follow the `cgc-design-system` skill for shared tokens, templates, components and visual consistency.

## 2. HTML and accessibility
- Use semantic HTML elements and meaningful document structure.
- Associate form controls with labels.
- Support keyboard navigation and visible focus states.
- Use ARIA only when native HTML semantics are insufficient.
- Provide accessible names for icon-only controls and meaningful alternative text for informative images.
- Ensure dialogs, menus and dynamic components have appropriate focus behavior.

## 3. JavaScript
- Prefer vanilla JavaScript for new code.
- Do not introduce jQuery unless an existing dependency or component explicitly requires it (for example, an already configured DataTables integration).
- Prefer standard APIs such as `fetch()`, `addEventListener()`, `querySelector()`, `FormData` and `AbortController`.
- Avoid polluting the global namespace and avoid inline event-handler attributes.
- Handle HTTP errors, rejected promises, malformed responses and request cancellation.
- Prevent duplicate submissions and provide clear loading, success and error states.
- Treat client-side validation as a usability aid, never as a replacement for server-side validation.
- Keep UI state predictable and avoid unnecessary DOM manipulation.

## 4. Bootstrap, CSS and responsive layout
- Use Bootstrap when it is already part of the project or a clear requirement for a new project.
- Check the current official documentation for the selected framework and use APIs, components and utility classes supported by the project's dependencies.
- When modifying an existing project, inspect its installed framework version first. Preserve compatibility unless the task explicitly includes an upgrade.
- Prefer utilities, components and design tokens from the framework already used by the project.
- Centralize shared styles and theme values; follow the `cgc-design-system` skill instead of adding page-specific copies.
- Avoid custom CSS when the same result can be achieved with the project's existing styles or framework.
- Keep responsive behavior usable on mobile, tablet and desktop.
- Avoid unnecessary overrides and overly specific selectors.
- Do not introduce another CSS framework without architectural justification.

## 5. Forms and asynchronous interactions
- Use correct input types, labels, constraints and helpful validation messages.
- Display validation errors next to the relevant controls where practical.
- Preserve entered values after recoverable errors.
- Disable or otherwise protect submit actions while a request is in progress.
- Handle empty results, network failures, authentication failures, authorization errors and server errors.
- Ensure destructive actions require clear user intent and confirmation.

## 6. Authentication-aware interfaces
- Reuse consistent login, logout, password recovery/change, MFA/2FA, SSO and session-expiry components where applicable.
- Represent authentication states clearly, including loading, signed-in, signed-out, reauthentication and expired-session states.
- Build navigation and action visibility from the application's real roles and permissions where available.
- Treat frontend guards and hidden controls as usability only. Never rely on them to protect data or operations; the backend must enforce authorization.
- Do not put credentials, session identifiers, access tokens or secrets in browser storage, URLs, HTML attributes or logs.
- Do not disclose account existence through overly specific login or password-reset messages.

## 7. Data presentation and localization
- Preserve UTF-8 and Polish-language content where required.
- Format dates, numbers and currency according to the application's locale.
- Keep presentation formatting separate from backend/database representations.
- Render untrusted data safely; do not inject it as HTML without a justified sanitization strategy.
- Preserve established labels and terminology.

## 8. Third-party assets
- Use the project's centralized library and asset registry where available.
- Do not add ad hoc CDN references to individual pages when a shared asset mechanism exists.
- Check whether existing dependencies already provide the required functionality.
- Verify compatibility, maintenance and licensing before adding a dependency.
- Do not upgrade libraries incidentally as part of unrelated work.

## 9. Verification and delivery
- Run configured JavaScript syntax checks or linting on modified files.
- Run relevant frontend tests when available.
- Inspect responsive states and interactive behavior where a usable environment exists.
- Check keyboard interaction, validation, loading and error states.
- Verify representative screens for different roles and permissions where applicable.
- Report which checks were actually performed.

## Core rule
Keep the frontend accessible, consistent with the existing application and as simple as possible. Prefer shared design-system components, native browser capabilities and existing project dependencies over unnecessary additions.
## Frontend performance
- Measure real user-visible bottlenecks before optimizing; avoid speculative complexity.
- Avoid unnecessary network requests, repeated DOM work, oversized assets and blocking scripts.
- Use pagination, filtering, debouncing or throttling where they improve large-data interactions without changing expected behavior.
- Load non-critical resources lazily where appropriate and preserve a usable initial render.
- Keep event listeners and asynchronous work under control; cancel obsolete requests when practical.
- Verify that performance improvements do not degrade accessibility, responsiveness or data correctness.
