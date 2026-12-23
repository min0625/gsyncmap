package gsyncmap

// ComparableMap is a generic, type-safe concurrent map wrapping [sync.Map].
//
// ComparableMap is a drop-in replacement for [Map] when the value type is
// comparable. The Value type constraint rejects non-comparable types such as
// slices, maps and funcs at compile time, so CompareAndDelete and
// CompareAndSwap are not deprecated here.
//
// They can still panic if Key or Value is an interface type, or a struct or array
// containing one: such types satisfy comparable, but may hold a non-comparable
// value (e.g. a []int stored in an any) at runtime.
//
// All other methods are promoted from the embedded [Map]; see its documentation.
//
// The zero value of ComparableMap is valid and ready to use. ComparableMap
// must not be copied after first use (same restriction as [sync.Map]).
type ComparableMap[Key, Value comparable] struct {
	Map[Key, Value]
}

// CompareAndDelete deletes the entry for key if its value is equal to oldVal.
// Returns true if the entry was deleted, or false if the key is not in the map or
// its value is not equal to oldVal.
//
// It can panic if Key or Value is, or contains, an interface; see [ComparableMap].
func (m *ComparableMap[Key, Value]) CompareAndDelete(key Key, oldVal Value) (deleted bool) {
	return m.Map.syncMap().CompareAndDelete(key, oldVal)
}

// CompareAndSwap swaps the oldVal and newVal values for key if the value stored in
// the map is equal to oldVal. Returns true if the swap was performed, or false if
// the key is not in the map or its value is not equal to oldVal.
//
// It can panic if Key or Value is, or contains, an interface; see [ComparableMap].
func (m *ComparableMap[Key, Value]) CompareAndSwap(key Key, oldVal, newVal Value) (swapped bool) {
	return m.Map.syncMap().CompareAndSwap(key, oldVal, newVal)
}
