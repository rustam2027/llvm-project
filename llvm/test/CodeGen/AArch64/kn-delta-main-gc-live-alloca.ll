; REQUIRES: aarch64-registered-target
; RUN: not --crash llc -O0 %s -o /dev/null 2>&1 | FileCheck %s

target triple = "arm64-apple-macosx"

declare void @foo()
declare void @use(ptr addrspace(1))
declare token @llvm.experimental.gc.statepoint.p0(i64, i32, ptr, i32, i32, ...)
declare ptr addrspace(1) @llvm.experimental.gc.relocate.p1(token, i32, i32)

; A primitive AS1 alloca is not a whole Kotlin object, even with gc.relocate.
define void @stack_object() gc "kotlin-native" {
  %obj = alloca i64, addrspace(1)
  %t = call token (i64, i32, ptr, i32, i32, ...)
      @llvm.experimental.gc.statepoint.p0(i64 0, i32 0,
          ptr elementtype(void ()) @foo, i32 0, i32 0, i32 0, i32 0)
      [ "gc-live"(ptr addrspace(1) %obj) ]
  %o1 = call ptr addrspace(1) @llvm.experimental.gc.relocate.p1(
      token %t, i32 0, i32 0)
  call void @use(ptr addrspace(1) %o1)
  ret void
}
; CHECK: LLVM ERROR: kotlin-native: a Direct GC root must be a whole
; CHECK-SAME: stack object with an ObjHeader
