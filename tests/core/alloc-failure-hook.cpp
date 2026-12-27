// Replacement operator new for the whole test executable; inert unless a
// FailAllocations is alive on the calling thread.

#include <cstddef>
#include <cstdlib>
#include <new>

#include "../test-support/alloc-failure.h"

void* operator new(std::size_t size) {
  if (g_failAllocations) {
    ++g_failedAllocations;
    throw std::bad_alloc();
  }
  if (void* const memory = std::malloc(size != 0 ? size : 1)) {
    return memory;
  }
  throw std::bad_alloc();
}

void operator delete(void* memory) noexcept { std::free(memory); }

void operator delete(void* memory, std::size_t) noexcept { std::free(memory); }
