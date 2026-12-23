# Generic Sync Map

[![Go Reference](https://pkg.go.dev/badge/github.com/min0625/gsyncmap.svg)](https://pkg.go.dev/github.com/min0625/gsyncmap)
[![codecov](https://codecov.io/gh/min0625/gsyncmap/branch/main/graph/badge.svg)](https://codecov.io/gh/min0625/gsyncmap)

**English** | [繁體中文](./README.zh-TW.md)

A generic, type-safe wrapper around [`sync.Map`](https://pkg.go.dev/sync#Map) for Go.

## Features

- **Type-safe** — keys and values are statically typed; no `any` casts at call sites.
- **Zero-value ready** — the zero value is usable immediately, just like `sync.Map`.
- **Familiar API** — mirrors the standard `sync.Map` method set.
- **No dependencies** — built entirely on the standard library.

## When to use

Most code should use a plain Go map with a `sync.Mutex` or `sync.RWMutex` instead. See
[`sync.Map`](https://pkg.go.dev/sync#Map) for the use cases it is optimized for.

## Installation

```sh
go get github.com/min0625/gsyncmap
```

Requires Go 1.24 or later.

## Quick start

```go
package main

import (
	"fmt"

	"github.com/min0625/gsyncmap"
)

func main() {
	var m gsyncmap.Map[string, int]

	m.Store("k1", 1)
	fmt.Println(m.Load("k1")) // 1 true
	fmt.Println(m.Load("k2")) // 0 false

	m.Delete("k1")
	fmt.Println(m.Load("k1")) // 0 false
}
```

Iterate over the entries with a `for`-`range` loop (the order is not specified):

```go
for key, value := range m.Range {
	fmt.Println(key, value)
}
```

When `CompareAndDelete` or `CompareAndSwap` is needed, use `ComparableMap`:

```go
package main

import (
	"fmt"

	"github.com/min0625/gsyncmap"
)

func main() {
	var m gsyncmap.ComparableMap[string, string]

	m.Store("k1", "v1")
	fmt.Println(m.CompareAndSwap("k1", "v1", "v2")) // true
	fmt.Println(m.Load("k1"))                       // v2 true
}
```

## Types

Use `Map` unless you need `CompareAndDelete` or `CompareAndSwap`; for those, use
`ComparableMap`. All other methods are the same.

| Type | Value constraint | `CompareAndDelete` / `CompareAndSwap` |
|------|------------------|----------------------------------------|
| [`Map[Key comparable, Value any]`](./map.go) | any type | **deprecated**: may panic if `Value` is not comparable (e.g. slice, map, func) |
| [`ComparableMap[Key, Value comparable]`](./comparable_map.go) | comparable types only, checked at compile time | safe unless `Key` or `Value` is or contains an interface |

Interface types (e.g. `any`), and structs or arrays containing one, satisfy `comparable`
but may hold a non-comparable value such as `[]int` at runtime, so `CompareAndDelete` and
`CompareAndSwap` can still panic on `ComparableMap`.

## Documentation

- API reference: [pkg.go.dev/github.com/min0625/gsyncmap](https://pkg.go.dev/github.com/min0625/gsyncmap)
- Runnable examples: [map_example_test.go](./map_example_test.go)

## License

See [LICENSE](./LICENSE).
