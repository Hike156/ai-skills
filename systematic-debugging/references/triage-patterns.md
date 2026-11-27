# Error-Specific Triage Patterns

Quick decision trees for common failure categories, before or alongside
Phase 1:

```
Test fails after a code change:
├── Did you change code the test covers?
│   └── YES → Check if the test or the code is wrong
│       ├── Test is outdated → Update the test
│       └── Code has a bug → Fix the code
├── Did you change unrelated code?
│   └── YES → Likely a side effect → Check shared state, imports, globals
└── Test was already flaky?
    └── Check for timing issues, order dependence, external dependencies

Build fails:
├── Type error → Read the error, check types at the cited location
├── Import error → Check the module exists, exports match, paths correct
├── Config error → Check build config files for syntax/schema issues
├── Dependency error → Check package manifest, reinstall
└── Environment error → Check runtime version, OS compatibility

Runtime error:
├── Null/undefined access → Something is missing that shouldn't be
│   → Check data flow: where does this value come from?
├── Network error / CORS → Check URLs, headers, server CORS config
├── Render error / blank UI → Check error boundary, console, component tree
└── Unexpected behavior, no error → Add logging at key points, verify data
```
