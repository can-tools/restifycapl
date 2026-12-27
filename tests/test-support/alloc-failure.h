#pragma once

// While a FailAllocations is alive, every operator new on this thread throws
// std::bad_alloc. The replacement operator new lives in
// tests/core/alloc-failure-hook.cpp.
inline thread_local bool g_failAllocations = false;
inline thread_local int g_failedAllocations = 0;

class FailAllocations {
 public:
  FailAllocations() {
    g_failedAllocations = 0;
    g_failAllocations = true;
  }
  ~FailAllocations() { g_failAllocations = false; }
  FailAllocations(const FailAllocations&) = delete;
  FailAllocations& operator=(const FailAllocations&) = delete;
};
