// init.hpp
#pragma once

#include <memory>
#ifdef TEMPER_TESTS
#include <std/testing.hpp>
#endif

namespace test_async {

// Runs the module's top level, once. Exported functions, constructors,
// static functions, and accessors run it first, so calling it is
// optional.
void global_init_init();


#ifdef TEMPER_TESTS
// Tests, which `test.cpp` runs.
void anAsyncBlock(std::shared_ptr<temper_std::Test> const & test);
void aLaterTurn(std::shared_ptr<temper_std::Test> const & test);
void awaits(std::shared_ptr<temper_std::Test> const & test);
void returnsAfterAnAwait(std::shared_ptr<temper_std::Test> const & t);
void awaitsInALoop(std::shared_ptr<temper_std::Test> const & test);
#endif

}  // namespace test_async

// init.cpp
#include <test-async/init.hpp>

#include <temper-core/temper_bubble.hpp>
#include <temper-core/str.hpp>
#include <temper-core/base_types.hpp>
#include <temper-core/int.hpp>
#include <temper-core/generator.hpp>
#include <temper-core/promise.hpp>
#include <cstdint>
#include <string>

namespace test_async {

namespace core = temper::core;

#ifdef TEMPER_TESTS
static std::shared_ptr<core::Promise<int32_t>> soon(int32_t n) {
  std::shared_ptr<core::PromiseBuilder<int32_t>> pb = core::PromiseBuilderNs::make<int32_t>();
  auto fn = [=]() -> std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> {
    std::shared_ptr<int32_t> caseIndex = std::make_shared<int32_t>(0);
    auto convertedCoroutine = [=](std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>>) -> std::shared_ptr<core::GeneratorResult<std::shared_ptr<core::Empty>>> {
      int32_t caseIndexLocal = (*caseIndex);
      *caseIndex = -1;
      switch (caseIndexLocal) {
        case 0:
          core::complete(pb, n);
          return core::doneResult();
        default:
          return core::doneResult();
      }
    };
    return core::safe_adapt_generator_fn<std::shared_ptr<core::Empty>>(convertedCoroutine);
  };
  core::async_run(fn);
  return core::getpromise(pb);
}

static std::shared_ptr<core::Promise<int32_t>> broken() {
  std::shared_ptr<core::PromiseBuilder<int32_t>> pb = core::PromiseBuilderNs::make<int32_t>();
  core::breakpromise(pb);
  return core::getpromise(pb);
}
#endif  // TEMPER_TESTS

void global_init_init() {}

}  // namespace test_async

#ifdef TEMPER_TESTS

namespace test_async {

void anAsyncBlock(std::shared_ptr<temper_std::Test> const & test) {
  auto fn = [=]() -> std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> {
    std::shared_ptr<int32_t> caseIndex = std::make_shared<int32_t>(0);
    auto convertedCoroutine = [=](std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>>) -> std::shared_ptr<core::GeneratorResult<std::shared_ptr<core::Empty>>> {
      int32_t caseIndexLocal = (*caseIndex);
      *caseIndex = -1;
      switch (caseIndexLocal) {
        case 0:
          test->assert_(core::Int::add(1, 1) == 2, []() -> core::Str { return TEMPER_STR("not shown"); });
          return core::doneResult();
        default:
          return core::doneResult();
      }
    };
    return core::safe_adapt_generator_fn<std::shared_ptr<core::Empty>>(convertedCoroutine);
  };
  core::async_run(fn);
}

void aLaterTurn(std::shared_ptr<temper_std::Test> const & test) {
  std::shared_ptr<core::PromiseBuilder<int32_t>> pb = core::PromiseBuilderNs::make<int32_t>();
  auto fn = [=]() -> std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> {
    std::shared_ptr<int32_t> caseIndex = std::make_shared<int32_t>(0);
    std::shared_ptr<int32_t> n = std::make_shared<int32_t>(0);
    std::shared_ptr<std::shared_ptr<core::Promise<int32_t>>> awaited = std::make_shared<std::shared_ptr<core::Promise<int32_t>>>(nullptr);
    auto convertedCoroutine = [=](std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> generator) -> std::shared_ptr<core::GeneratorResult<std::shared_ptr<core::Empty>>> {
      while (true) {
        int32_t caseIndexLocal = (*caseIndex);
        *caseIndex = -1;
        switch (caseIndexLocal) {
          case 0:
            try {
              *awaited = core::getpromise(pb);
              *caseIndex = 3;
              core::awake_upon((*awaited), generator);
              return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
            } catch (core::TemperBubble const &) {
              *caseIndex = 1;
            }
            break;
          case 1:
            *n = -1;
            *caseIndex = 2;
            break;
          case 2:
            test->assert_((*n) == 1, [=]() -> core::Str { return "later turn got " + std::to_string((*n)); });
            return core::doneResult();
          case 3:
            try {
              *n = core::get_promise_result_sync((*awaited));
              *caseIndex = 2;
            } catch (core::TemperBubble const &) {
              *caseIndex = 1;
            }
            break;
          default:
            return core::doneResult();
        }
      }
    };
    return core::safe_adapt_generator_fn<std::shared_ptr<core::Empty>>(convertedCoroutine);
  };
  core::async_run(fn);
  auto fn3 = [=]() -> std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> {
    std::shared_ptr<int32_t> caseIndex = std::make_shared<int32_t>(0);
    auto convertedCoroutine = [=](std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>>) -> std::shared_ptr<core::GeneratorResult<std::shared_ptr<core::Empty>>> {
      int32_t caseIndexLocal = (*caseIndex);
      *caseIndex = -1;
      switch (caseIndexLocal) {
        case 0:
          core::complete(pb, 1);
          return core::doneResult();
        default:
          return core::doneResult();
      }
    };
    return core::safe_adapt_generator_fn<std::shared_ptr<core::Empty>>(convertedCoroutine);
  };
  core::async_run(fn3);
}

void awaits(std::shared_ptr<temper_std::Test> const & test) {
  std::shared_ptr<temper_std::Test> t = test;
  t->beginAwaiting();
  auto fn = [=]() -> std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> {
    std::shared_ptr<int32_t> caseIndex = std::make_shared<int32_t>(0);
    std::shared_ptr<int32_t> n = std::make_shared<int32_t>(0);
    std::shared_ptr<int32_t> actual = std::make_shared<int32_t>(0);
    std::shared_ptr<int32_t> expected = std::make_shared<int32_t>(0);
    std::shared_ptr<int32_t> actual2 = std::make_shared<int32_t>(0);
    std::shared_ptr<int32_t> expected2 = std::make_shared<int32_t>(0);
    std::shared_ptr<int32_t> r = std::make_shared<int32_t>(0);
    std::shared_ptr<int32_t> actual3 = std::make_shared<int32_t>(0);
    std::shared_ptr<int32_t> expected3 = std::make_shared<int32_t>(0);
    std::shared_ptr<std::shared_ptr<core::Promise<int32_t>>> awaited = std::make_shared<std::shared_ptr<core::Promise<int32_t>>>(nullptr);
    std::shared_ptr<bool> t2 = std::make_shared<bool>(false);
    std::shared_ptr<int32_t> t3 = std::make_shared<int32_t>(0);
    std::shared_ptr<std::shared_ptr<core::Promise<int32_t>>> awaited2 = std::make_shared<std::shared_ptr<core::Promise<int32_t>>>(nullptr);
    std::shared_ptr<std::shared_ptr<core::Promise<int32_t>>> awaited3 = std::make_shared<std::shared_ptr<core::Promise<int32_t>>>(nullptr);
    std::shared_ptr<std::shared_ptr<core::Promise<int32_t>>> awaited4 = std::make_shared<std::shared_ptr<core::Promise<int32_t>>>(nullptr);
    auto convertedCoroutine = [=](std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> generator) -> std::shared_ptr<core::GeneratorResult<std::shared_ptr<core::Empty>>> {
      while (true) {
        int32_t caseIndexLocal = (*caseIndex);
        *caseIndex = -1;
        switch (caseIndexLocal) {
          case 0:
            try {
              *awaited = soon(1);
              *caseIndex = 2;
              core::awake_upon((*awaited), generator);
              return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
            } catch (core::TemperBubble const &) {
              *caseIndex = 1;
            }
            break;
          case 1:
            t->endAwaiting(true);
            *caseIndex = -1;
            break;
          case 2:
            try {
              *n = core::get_promise_result_sync((*awaited));
              {
                *actual = (*n);
                *expected = 1;
                test->assert_((*actual) == (*expected), [=]() -> core::Str { return "expected n == (" + std::to_string((*expected)) + ") not (" + std::to_string((*actual)) + ")"; });
              }
              *awaited2 = soon((*n));
              *caseIndex = 3;
              core::awake_upon((*awaited2), generator);
              return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
            } catch (core::TemperBubble const &) {
              *caseIndex = 1;
            }
            break;
          case 3:
            try {
              *t3 = core::get_promise_result_sync((*awaited2));
              *t2 = (*t3) == 1;
              if ((*t2)) {
                *caseIndex = 4;
              } else {
                *caseIndex = 6;
              }
            } catch (core::TemperBubble const &) {
              *caseIndex = 1;
            }
            break;
          case 4:
            try {
              *awaited3 = soon(2);
              *caseIndex = 7;
              core::awake_upon((*awaited3), generator);
              return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
            } catch (core::TemperBubble const &) {
              *caseIndex = 1;
            }
            break;
          case 5:
            try {
              *awaited4 = broken();
              *caseIndex = 10;
              core::awake_upon((*awaited4), generator);
              return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
            } catch (core::TemperBubble const &) {
              *caseIndex = 8;
            }
            break;
          case 6:
            try {
              {
                test->assert_(false, []() -> core::Str { return TEMPER_STR("expected false"); });
              }
              *caseIndex = 5;
            } catch (core::TemperBubble const &) {
              *caseIndex = 1;
            }
            break;
          case 7:
            try {
              *actual2 = core::get_promise_result_sync((*awaited3));
              *expected2 = 2;
              test->assert_((*actual2) == (*expected2), [=]() -> core::Str { return "expected await soon(2) == (" + std::to_string((*expected2)) + ") not (" + std::to_string((*actual2)) + ")"; });
              *caseIndex = 5;
            } catch (core::TemperBubble const &) {
              *caseIndex = 1;
            }
            break;
          case 8:
            try {
              *r = 5;
              *caseIndex = 9;
            } catch (core::TemperBubble const &) {
              *caseIndex = 1;
            }
            break;
          case 9:
            try {
              {
                *actual3 = (*r);
                *expected3 = 5;
                test->assert_((*actual3) == (*expected3), [=]() -> core::Str { return "expected r == (" + std::to_string((*expected3)) + ") not (" + std::to_string((*actual3)) + ")"; });
              }
              t->endAwaiting(false);
              *caseIndex = -1;
            } catch (core::TemperBubble const &) {
              *caseIndex = 1;
            }
            break;
          case 10:
            try {
              *r = core::get_promise_result_sync((*awaited4));
              *caseIndex = 9;
            } catch (core::TemperBubble const &) {
              *caseIndex = 8;
            }
            break;
          default:
            return core::doneResult();
        }
      }
    };
    return core::safe_adapt_generator_fn<std::shared_ptr<core::Empty>>(convertedCoroutine);
  };
  core::async_run(fn);
}

void returnsAfterAnAwait(std::shared_ptr<temper_std::Test> const & t) {
  std::shared_ptr<temper_std::Test> t2 = t;
  t2->beginAwaiting();
  auto fn = [=]() -> std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> {
    std::shared_ptr<int32_t> caseIndex = std::make_shared<int32_t>(0);
    std::shared_ptr<bool> t3 = std::make_shared<bool>(false);
    std::shared_ptr<int32_t> t4 = std::make_shared<int32_t>(0);
    std::shared_ptr<std::shared_ptr<core::Promise<int32_t>>> awaited = std::make_shared<std::shared_ptr<core::Promise<int32_t>>>(nullptr);
    auto convertedCoroutine = [=](std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> generator) -> std::shared_ptr<core::GeneratorResult<std::shared_ptr<core::Empty>>> {
      while (true) {
        int32_t caseIndexLocal = (*caseIndex);
        *caseIndex = -1;
        switch (caseIndexLocal) {
          case 0:
            try {
              *awaited = soon(1);
              *caseIndex = 2;
              core::awake_upon((*awaited), generator);
              return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
            } catch (core::TemperBubble const &) {
              *caseIndex = 1;
            }
            break;
          case 1:
            t2->endAwaiting(true);
            *caseIndex = -1;
            break;
          case 2:
            try {
              *t4 = core::get_promise_result_sync((*awaited));
              *t3 = (*t4) == 1;
              if ((*t3)) {
                *caseIndex = 3;
              } else {
                *caseIndex = 4;
              }
            } catch (core::TemperBubble const &) {
              *caseIndex = 1;
            }
            break;
          case 3:
            try {
              t2->endAwaiting(false);
              return core::doneResult();
            } catch (core::TemperBubble const &) {
              *caseIndex = 1;
            }
            break;
          case 4:
            try {
              t->assert_(false, []() -> core::Str { return TEMPER_STR("unreached"); });
              t2->endAwaiting(false);
              *caseIndex = -1;
            } catch (core::TemperBubble const &) {
              *caseIndex = 1;
            }
            break;
          default:
            return core::doneResult();
        }
      }
    };
    return core::safe_adapt_generator_fn<std::shared_ptr<core::Empty>>(convertedCoroutine);
  };
  core::async_run(fn);
}

void awaitsInALoop(std::shared_ptr<temper_std::Test> const & test) {
  std::shared_ptr<temper_std::Test> t = test;
  t->beginAwaiting();
  auto fn = [=]() -> std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> {
    std::shared_ptr<int32_t> caseIndex = std::make_shared<int32_t>(0);
    std::shared_ptr<int32_t> sum = std::make_shared<int32_t>(0);
    std::shared_ptr<int32_t> i = std::make_shared<int32_t>(0);
    std::shared_ptr<int32_t> k = std::make_shared<int32_t>(0);
    std::shared_ptr<int32_t> actual = std::make_shared<int32_t>(0);
    std::shared_ptr<int32_t> expected = std::make_shared<int32_t>(0);
    std::shared_ptr<int32_t> actual2 = std::make_shared<int32_t>(0);
    std::shared_ptr<int32_t> expected2 = std::make_shared<int32_t>(0);
    std::shared_ptr<std::shared_ptr<core::Promise<int32_t>>> awaited = std::make_shared<std::shared_ptr<core::Promise<int32_t>>>(nullptr);
    auto convertedCoroutine = [=](std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> generator) -> std::shared_ptr<core::GeneratorResult<std::shared_ptr<core::Empty>>> {
      while (true) {
        int32_t caseIndexLocal = (*caseIndex);
        *caseIndex = -1;
        switch (caseIndexLocal) {
          case 0:
            try {
              *sum = 0;
              *i = 0;
              *caseIndex = 2;
            } catch (core::TemperBubble const &) {
              *caseIndex = 1;
            }
            break;
          case 1:
            t->endAwaiting(true);
            *caseIndex = -1;
            break;
          case 2:
            try {
              if ((*i) < 4) {
                *caseIndex = 3;
              } else {
                *caseIndex = 4;
              }
            } catch (core::TemperBubble const &) {
              *caseIndex = 1;
            }
            break;
          case 3:
            try {
              if ((*i) == 1) {
                *i = core::Int::add((*i), 1);
                *caseIndex = 2;
                continue;
              }
              if ((*i) == 3) {
                *caseIndex = 4;
                continue;
              }
              *caseIndex = 7;
            } catch (core::TemperBubble const &) {
              *caseIndex = 1;
            }
            break;
          case 4:
            try {
              {
                *actual2 = (*sum);
                *expected2 = 2;
                test->assert_((*actual2) == (*expected2), [=]() -> core::Str { return "expected sum == (" + std::to_string((*expected2)) + ") not (" + std::to_string((*actual2)) + ")"; });
              }
              t->endAwaiting(false);
              *caseIndex = -1;
            } catch (core::TemperBubble const &) {
              *caseIndex = 1;
            }
            break;
          case 5:
            try {
              *k = -1;
              *caseIndex = 6;
            } catch (core::TemperBubble const &) {
              *caseIndex = 1;
            }
            break;
          case 6:
            try {
              {
                *actual = (*k);
                *expected = (*i);
                bool boolean = (*actual) == (*expected);
                int32_t actual3 = (*actual);
                int32_t expected3 = (*expected);
                test->assert_(boolean, [=]() -> core::Str { return "expected k == (" + std::to_string(expected3) + ") not (" + std::to_string(actual3) + ")"; });
              }
              *sum = core::Int::add((*sum), (*k));
              *i = core::Int::add((*i), 1);
              *caseIndex = 2;
            } catch (core::TemperBubble const &) {
              *caseIndex = 1;
            }
            break;
          case 7:
            try {
              *awaited = soon((*i));
              *caseIndex = 8;
              core::awake_upon((*awaited), generator);
              return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
            } catch (core::TemperBubble const &) {
              *caseIndex = 5;
            }
            break;
          case 8:
            try {
              *k = core::get_promise_result_sync((*awaited));
              *caseIndex = 6;
            } catch (core::TemperBubble const &) {
              *caseIndex = 5;
            }
            break;
          default:
            return core::doneResult();
        }
      }
    };
    return core::safe_adapt_generator_fn<std::shared_ptr<core::Empty>>(convertedCoroutine);
  };
  core::async_run(fn);
}

}  // namespace test_async

#endif  // TEMPER_TESTS

// main.cpp
#include "test-async/init.hpp"

int main() {
  test_async::global_init_init();
}

// test.cpp
#include "test-async/init.hpp"
#include "temper-core/test_main.hpp"
#include <temper-core/str.hpp>
#include <temper-core/base_types.hpp>
#include <string>

int main() {
  test_async::global_init_init();
  temper_std::global_init_testing();
  return temper::core::run_tests({
      {"an async block", [] {
        auto test = temper_std::Test::make();
        test_async::anAsyncBlock(test);
        test->finishAwaiting();
        auto messages = test->messagesCombined();
        return temper::core::TestOutcome{
            test->get_passing(),
            temper::core::is_null(messages) ? std::string() : temper::core::Str(messages).str()};
      }},
      {"a later turn", [] {
        auto test = temper_std::Test::make();
        test_async::aLaterTurn(test);
        test->finishAwaiting();
        auto messages = test->messagesCombined();
        return temper::core::TestOutcome{
            test->get_passing(),
            temper::core::is_null(messages) ? std::string() : temper::core::Str(messages).str()};
      }},
      {"awaits", [] {
        auto test = temper_std::Test::make();
        test_async::awaits(test);
        test->finishAwaiting();
        auto messages = test->messagesCombined();
        return temper::core::TestOutcome{
            test->get_passing(),
            temper::core::is_null(messages) ? std::string() : temper::core::Str(messages).str()};
      }},
      {"returns after an await", [] {
        auto test = temper_std::Test::make();
        test_async::returnsAfterAnAwait(test);
        test->finishAwaiting();
        auto messages = test->messagesCombined();
        return temper::core::TestOutcome{
            test->get_passing(),
            temper::core::is_null(messages) ? std::string() : temper::core::Str(messages).str()};
      }},
      {"awaits in a loop", [] {
        auto test = temper_std::Test::make();
        test_async::awaitsInALoop(test);
        test->finishAwaiting();
        auto messages = test->messagesCombined();
        return temper::core::TestOutcome{
            test->get_passing(),
            temper::core::is_null(messages) ? std::string() : temper::core::Str(messages).str()};
      }},
  });
}

// CMakeLists.txt
# Generated by Temper.
cmake_minimum_required(VERSION 3.10)
project(test-async LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 14)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
find_package(Threads REQUIRED)

add_library(test-async init.cpp)
target_include_directories(test-async PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/..)
target_link_libraries(test-async PUBLIC Threads::Threads)

add_executable(test-async-main main.cpp)
target_link_libraries(test-async-main PRIVATE test-async)

if(EXISTS ${CMAKE_CURRENT_SOURCE_DIR}/../std/CMakeLists.txt)
  if(NOT TARGET std)
    add_subdirectory(${CMAKE_CURRENT_SOURCE_DIR}/../std ${CMAKE_CURRENT_BINARY_DIR}/std)
  endif()
  add_executable(test-async-test test.cpp init.cpp)
  target_compile_definitions(test-async-test PRIVATE TEMPER_TESTS)
  target_include_directories(test-async-test PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/..)
  target_link_libraries(test-async-test PRIVATE Threads::Threads std)
endif()

