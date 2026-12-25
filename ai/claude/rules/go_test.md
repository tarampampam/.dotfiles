---
paths:
  - "**/*_test.go"
---

- External test package (black-box) - `package foo_test`, not `package foo` (prevents accidental access to
  unexported identifiers). Need an unexported symbol in a test? Ask the user first about this, and after his approval
  re-export it from a separate `export_test.go` that lives in `package foo` - the test files themselves stay black-box.
- One `_test.go` file per tested source file - `utils.go` -> `utils_test.go`, `runner.go` -> `runner_test.go`.
  Mocks/fakes/helpers shared across several test files go in their own `_test.go` (e.g. an `http_test.go` that
  holds only the mock HTTP plumbing).
- Both the outer `t.Parallel()` and the inner `t.Parallel()` (inside each `t.Run`) are required.
- Map-based table-driven tests - maps (not slices) give random iteration order, which surfaces ordering-dependent
  bugs. Map key = test case name; value = anonymous struct of inputs (`give*`) and expectations (`want*`).
- Mix styles inside one `TestXxx`: a map table for the repetitive input-validation / error cases, plus standalone
  named `t.Run(...)` subtests for behavior that does not fit a table (concurrency, channels, context cancellation,
  timing, multi-property assertions). Not everything has to be a table.
- Prefer `t.Context()`, `t.TempDir()`, `t.Cleanup(...)` over hand-rolled setup/teardown.

**Choose the assertion library from the project - do not assume**. Before writing, figure out what the project uses:

1. Read the nearest `go.mod` (walk up). If it requires `github.com/stretchr/testify`, use `testify/assert`
   (or `require`).
2. Otherwise, grep sibling tests - same dir, else the nearest dir that has `*_test.go` - for a project-local
   assert package (e.g. `<module>/internal/testutil/assert`) and use that.
3. If neither exists, use the stdlib `testing` only (`t.Fatalf` / `t.Errorf`) - add no new dependency.

Match whatever import the surrounding tests already use. Then **quickly read the chosen package's exported API**
(its source, or `go doc <pkg>`) to learn which assertion functions and signatures actually exist - do not assume
names, they differ per package. The `assert.*` calls in the examples below use testify-style names **for
illustration only**; map each to whatever the chosen package actually provides. With the stdlib option there is no
helper at all - assert inline (`if got != want { t.Fatalf("got %v, want %v", got, want) }`).

**Mocks/fakes are handwritten and minimal - no mock frameworks**. Pick the lightest shape that fits:

- single-method interface -> a function type that implements it:
  ```go
  type mockHTTPClient func(*http.Request) (*http.Response, error)

  func (m mockHTTPClient) Do(req *http.Request) (*http.Response, error) { return m(req) }
  ```
- a dependency reused with different behavior per case -> a struct holding the behavior as a func field:
  ```go
  type fakeUploader struct {
    fn func(ctx context.Context, src io.ReadSeeker, filename string) (*url.URL, error)
  }

  func (f *fakeUploader) Upload(ctx context.Context, src io.ReadSeeker, filename string) (*url.URL, error) {
    return f.fn(ctx, src, filename)
  }
  ```
- a narrow stub of a big interface -> a minimal custom type implementing only what the test exercises
  (e.g. `type fakeSeeker int64`).

Naming: `mock*` / `fake*`; response/value builders `newFake*`. Put shared mocks/helpers at the bottom of the file.

Unit test pattern:

```go
package mypkg_test

import (
  "context"
  "errors"
  "testing"

  // assertion pkg chosen per the project (see above); this example uses a project-local one:
  "<module>/internal/testutil/assert"

  "<module>/internal/mypkg"
)

func TestService_Do(t *testing.T) {
  t.Parallel()

  // behavior-specific case that does not fit a table -> standalone named subtest
  t.Run("streams until the context is canceled", func(t *testing.T) {
    t.Parallel()

    // ... sequential / concurrency / timing assertions
  })

  someError := errors.New("test error")

  // repetitive input-validation + error cases -> map table
  for name, tc := range map[string]struct {
    giveDep   *fakeDep // give* prefix for all inputs
    giveInput Input

    wantResult Result // want* prefix for all expectations
    wantErr    string // non-empty => expect an error whose message contains this substring
  }{
    "success": {
      giveDep:    &fakeDep{fn: func(Input) (Result, error) { return Result{OK: true}, nil }},
      giveInput:  Input{...},
      wantResult: Result{OK: true},
    },
    "dependency error": {
      giveDep:   &fakeDep{fn: func(Input) (Result, error) { return Result{}, someError }},
      giveInput: Input{...},
      wantErr:   someError.Error(),
    },
  } {
    t.Run(name, func(t *testing.T) {
      t.Parallel()

      got, err := mypkg.New(tc.giveDep).Do(t.Context(), tc.giveInput)

      if tc.wantErr != "" {
        assert.ErrorContains(t, err, tc.wantErr)
        assert.Nil(t, got)

        return
      }

      assert.NoError(t, err)
      assert.Equal(t, tc.wantResult, got) // Equal: comparable types; DeepEqual for slices/maps/nested structs
    })
  }
}

// --------------------------------------------------------------------------------------------------------------------

type fakeDep struct {
  fn func(Input) (Result, error)
}

func (f *fakeDep) Do(_ context.Context, in Input) (Result, error) { return f.fn(in) }
```

**Error assertions**. Default: `wantErr string` + `ErrorContains` (substring match). For a sentinel, use
`ErrorIs(t, err, ErrNotFound)`. To assert on a typed error's fields, extract it in a dedicated named subtest
(not a table case) and check the fields:

```go
ee, ok := errors.AsType[*ExitError](err) // Go 1.26+
assert.True(t, ok)
assert.Equal(t, 2, ee.Code)
assert.Contains(t, ee.Stderr, "unknown command")
```

**Equality**. `Equal` for comparable values; `DeepEqual` for non-comparable ones (slices, maps, structs that
contain them).
