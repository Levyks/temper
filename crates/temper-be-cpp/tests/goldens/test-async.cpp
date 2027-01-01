// init.hpp
#pragma once

#include <temper-core/str.hpp>
#include <temper-core/failure.hpp>
#include <cstdint>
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
struct PortError;
struct PortClosed;

struct PortError : public virtual temper::core::Failure {};

struct PortClosed : public virtual PortError {
  int32_t port;
  static std::shared_ptr<PortClosed> make(int32_t port);
  temper::core::Str get_message() const override;
  int32_t get_port() const;
};

// Tests, which `test.cpp` runs.
void failsInAnAsyncBlock(std::shared_ptr<temper_std::Test> const & test);
void passesInAnAsyncBlock(std::shared_ptr<temper_std::Test> const & test);
void failsInALaterTurn(std::shared_ptr<temper_std::Test> const & test);
void passesAfterALaterTurn(std::shared_ptr<temper_std::Test> const & test);
void failsHardInAnAsyncBlock(std::shared_ptr<temper_std::Test> const & test);
void diesInAnAsyncBlock(std::shared_ptr<temper_std::Test> const &);
void passesAfter(std::shared_ptr<temper_std::Test> const & test);
void waitsOnNothing(std::shared_ptr<temper_std::Test> const & test);
void ownFailureWins(std::shared_ptr<temper_std::Test> const & test);
void awaits(std::shared_ptr<temper_std::Test> const & test);
void returnsAfterAnAwait(std::shared_ptr<temper_std::Test> const & t);
void returnsInAHandler(std::shared_ptr<temper_std::Test> const & test);
void awaitsInALoop(std::shared_ptr<temper_std::Test> const & test);
void failsAfterAnAwait(std::shared_ptr<temper_std::Test> const & test);
void failsHardAfterAnAwait(std::shared_ptr<temper_std::Test> const & test);
void awaitsABrokenPromise(std::shared_ptr<temper_std::Test> const & test);
void throwsAfterAnAwait(std::shared_ptr<temper_std::Test> const & test);
void neverEnds(std::shared_ptr<temper_std::Test> const & test);
#endif

}  // namespace test_async

// init.cpp
#include <test-async/init.hpp>

#include <temper-core/nullable_param.hpp>
#include <temper-core/base_types.hpp>
#include <temper-core/list.hpp>
#include <temper-core/int.hpp>
#include <temper-core/generator.hpp>
#include <temper-core/promise.hpp>
#include <temper-core/expected.hpp>
#include <string>
#include <vector>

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

std::shared_ptr<PortClosed> PortClosed::make(int32_t port) {
  std::shared_ptr<PortClosed> self = std::make_shared<PortClosed>();
  self->port = port;
  return self;
}

core::Str PortClosed::get_message() const {
  return "port closed (port: " + std::to_string(this->port) + ")";
}

int32_t PortClosed::get_port() const {
  return this->port;
}

static core::Expected<int32_t, std::shared_ptr<PortClosed>> open(int32_t port) {
  return core::unexpected(PortClosed::make(port));
}
#endif  // TEMPER_TESTS

void global_init_init() {}

}  // namespace test_async

#ifdef TEMPER_TESTS

namespace test_async {

void failsInAnAsyncBlock(std::shared_ptr<temper_std::Test> const & test) {
  auto fn = [=]() -> std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> {
    std::shared_ptr<int32_t> caseIndex = std::make_shared<int32_t>(0);
    auto convertedCoroutine = [=](std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>>) -> std::shared_ptr<core::GeneratorResult<std::shared_ptr<core::Empty>>> {
      int32_t caseIndexLocal = (*caseIndex);
      *caseIndex = -1;
      switch (caseIndexLocal) {
        case 0:
          test->assert_(core::Int::add(1, 1) == 3, []() -> core::Expected<core::Str, core::Never> { return TEMPER_STR("failed in async"); });
          return core::doneResult();
        default:
          return core::doneResult();
      }
    };
    return core::safe_adapt_generator_fn<std::shared_ptr<core::Empty>>(convertedCoroutine);
  };
  core::async_run(fn);
}

void passesInAnAsyncBlock(std::shared_ptr<temper_std::Test> const & test) {
  auto fn = [=]() -> std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> {
    std::shared_ptr<int32_t> caseIndex = std::make_shared<int32_t>(0);
    auto convertedCoroutine = [=](std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>>) -> std::shared_ptr<core::GeneratorResult<std::shared_ptr<core::Empty>>> {
      int32_t caseIndexLocal = (*caseIndex);
      *caseIndex = -1;
      switch (caseIndexLocal) {
        case 0:
          test->assert_(core::Int::add(1, 1) == 2, []() -> core::Expected<core::Str, core::Never> { return TEMPER_STR("not shown"); });
          return core::doneResult();
        default:
          return core::doneResult();
      }
    };
    return core::safe_adapt_generator_fn<std::shared_ptr<core::Empty>>(convertedCoroutine);
  };
  core::async_run(fn);
}

void failsInALaterTurn(std::shared_ptr<temper_std::Test> const & test) {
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
            *awaited = core::getpromise(pb);
            *caseIndex = 3;
            core::awake_upon((*awaited), generator);
            return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
          case 1:
            *n = -1;
            *caseIndex = 2;
            break;
          case 2:
            test->assert_((*n) == 2, [=]() -> core::Expected<core::Str, core::Never> { return "later turn got " + std::to_string((*n)); });
            return core::doneResult();
          case 3: {
            auto Result = core::get_promise_result_sync((*awaited));
            if (Result.has_value()) {
              *n = *Result;
            } else {
              *caseIndex = 1;
              continue;
            }
            *caseIndex = 2;
            break;
          }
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

void passesAfterALaterTurn(std::shared_ptr<temper_std::Test> const & test) {
  int32_t actual = core::Int::add(1, 1);
  int32_t expected = 2;
  test->assert_(actual == expected, [=]() -> core::Expected<core::Str, core::Never> { return "expected 1 + 1 == (" + std::to_string(expected) + ") not (" + std::to_string(actual) + ")"; });
}

void failsHardInAnAsyncBlock(std::shared_ptr<temper_std::Test> const & test) {
  auto fn = [=]() -> std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> {
    std::shared_ptr<int32_t> caseIndex = std::make_shared<int32_t>(0);
    auto convertedCoroutine = [=](std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>>) -> std::shared_ptr<core::GeneratorResult<std::shared_ptr<core::Empty>>> {
      int32_t caseIndexLocal = (*caseIndex);
      *caseIndex = -1;
      switch (caseIndexLocal) {
        case 0:
          test->fail(TEMPER_STR("failed hard in async"));
          core::panic();
        default:
          return core::doneResult();
      }
    };
    return core::safe_adapt_generator_fn<std::shared_ptr<core::Empty>>(convertedCoroutine);
  };
  core::async_run(fn);
}

void diesInAnAsyncBlock(std::shared_ptr<temper_std::Test> const &) {
  auto fn = []() -> std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> {
    std::shared_ptr<int32_t> caseIndex = std::make_shared<int32_t>(0);
    auto convertedCoroutine = [=](std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>>) -> std::shared_ptr<core::GeneratorResult<std::shared_ptr<core::Empty>>> {
      int32_t caseIndexLocal = (*caseIndex);
      *caseIndex = -1;
      switch (caseIndexLocal) {
        case 0:
          core::panic();
        default:
          return core::doneResult();
      }
    };
    return core::safe_adapt_generator_fn<std::shared_ptr<core::Empty>>(convertedCoroutine);
  };
  core::async_run(fn);
}

void passesAfter(std::shared_ptr<temper_std::Test> const & test) {
  int32_t actual = core::Int::add(1, 1);
  int32_t expected = 2;
  test->assert_(actual == expected, [=]() -> core::Expected<core::Str, core::Never> { return "expected 1 + 1 == (" + std::to_string(expected) + ") not (" + std::to_string(actual) + ")"; });
}

void waitsOnNothing(std::shared_ptr<temper_std::Test> const & test) {
  std::shared_ptr<core::PromiseBuilder<int32_t>> never = core::PromiseBuilderNs::make<int32_t>();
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
            *awaited = core::getpromise(never);
            *caseIndex = 3;
            core::awake_upon((*awaited), generator);
            return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
          case 1:
            *n = -1;
            *caseIndex = 2;
            break;
          case 2:
            test->assert_(false, [=]() -> core::Expected<core::Str, core::Never> { return "ran " + std::to_string((*n)); });
            return core::doneResult();
          case 3: {
            auto Result = core::get_promise_result_sync((*awaited));
            if (Result.has_value()) {
              *n = *Result;
            } else {
              *caseIndex = 1;
              continue;
            }
            *caseIndex = 2;
            break;
          }
          default:
            return core::doneResult();
        }
      }
    };
    return core::safe_adapt_generator_fn<std::shared_ptr<core::Empty>>(convertedCoroutine);
  };
  core::async_run(fn);
}

void ownFailureWins(std::shared_ptr<temper_std::Test> const & test) {
  test->assert_(false, []() -> core::Expected<core::Str, core::Never> { return TEMPER_STR("soft failure"); });
  auto fn2 = [=]() -> std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> {
    std::shared_ptr<int32_t> caseIndex = std::make_shared<int32_t>(0);
    auto convertedCoroutine = [=](std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>>) -> std::shared_ptr<core::GeneratorResult<std::shared_ptr<core::Empty>>> {
      int32_t caseIndexLocal = (*caseIndex);
      *caseIndex = -1;
      switch (caseIndexLocal) {
        case 0:
          test->fail(TEMPER_STR("async failure"));
          core::panic();
        default:
          return core::doneResult();
      }
    };
    return core::safe_adapt_generator_fn<std::shared_ptr<core::Empty>>(convertedCoroutine);
  };
  core::async_run(fn2);
  std::shared_ptr<std::vector<int32_t>> ls = core::List::make<int32_t>(1);
  int32_t actual = core::List::get<int32_t>(ls, 5);
  int32_t expected = 1;
  test->assert_(actual == expected, [=]() -> core::Expected<core::Str, core::Never> { return "expected ls[5] == (" + std::to_string(expected) + ") not (" + std::to_string(actual) + ")"; });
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
    std::shared_ptr<std::shared_ptr<core::BrokenPromise>> e = std::make_shared<std::shared_ptr<core::BrokenPromise>>(nullptr);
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
            *awaited = soon(1);
            *caseIndex = 2;
            core::awake_upon((*awaited), generator);
            return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
          case 1:
            t->endAwaiting((*e)->get_message());
            *caseIndex = -1;
            break;
          case 2: {
            auto Result = core::get_promise_result_sync((*awaited));
            if (Result.has_value()) {
              *n = *Result;
              {
                *actual = (*n);
                *expected = 1;
                test->assert_((*actual) == (*expected), [=]() -> core::Expected<core::Str, core::Never> { return "expected n == (" + std::to_string((*expected)) + ") not (" + std::to_string((*actual)) + ")"; });
              }
              *awaited2 = soon((*n));
            } else {
              std::shared_ptr<core::BrokenPromise> failure = Result.error();
              *e = failure;
              *caseIndex = 1;
              continue;
            }
            *caseIndex = 3;
            core::awake_upon((*awaited2), generator);
            return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
          }
          case 3: {
            auto Result2 = core::get_promise_result_sync((*awaited2));
            if (Result2.has_value()) {
              *t3 = *Result2;
              *t2 = (*t3) == 1;
              if ((*t2)) {
                *caseIndex = 4;
              } else {
                *caseIndex = 6;
              }
            } else {
              std::shared_ptr<core::BrokenPromise> failure = Result2.error();
              *e = failure;
              *caseIndex = 1;
              continue;
            }
            break;
          }
          case 4:
            *awaited3 = soon(2);
            *caseIndex = 7;
            core::awake_upon((*awaited3), generator);
            return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
          case 5:
            *awaited4 = broken();
            *caseIndex = 10;
            core::awake_upon((*awaited4), generator);
            return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
          case 6:
            {
              test->assert_(false, []() -> core::Expected<core::Str, core::Never> { return TEMPER_STR("expected false"); });
            }
            *caseIndex = 5;
            break;
          case 7: {
            auto Result3 = core::get_promise_result_sync((*awaited3));
            if (Result3.has_value()) {
              *actual2 = *Result3;
              *expected2 = 2;
              test->assert_((*actual2) == (*expected2), [=]() -> core::Expected<core::Str, core::Never> { return "expected await soon(2) == (" + std::to_string((*expected2)) + ") not (" + std::to_string((*actual2)) + ")"; });
            } else {
              std::shared_ptr<core::BrokenPromise> failure = Result3.error();
              *e = failure;
              *caseIndex = 1;
              continue;
            }
            *caseIndex = 5;
            break;
          }
          case 8:
            *r = 5;
            *caseIndex = 9;
            break;
          case 9:
            {
              *actual3 = (*r);
              *expected3 = 5;
              test->assert_((*actual3) == (*expected3), [=]() -> core::Expected<core::Str, core::Never> { return "expected r == (" + std::to_string((*expected3)) + ") not (" + std::to_string((*actual3)) + ")"; });
            }
            t->endAwaiting(nullptr);
            *caseIndex = -1;
            break;
          case 10: {
            auto Result4 = core::get_promise_result_sync((*awaited4));
            if (Result4.has_value()) {
              *r = *Result4;
            } else {
              *caseIndex = 8;
              continue;
            }
            *caseIndex = 9;
            break;
          }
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
    std::shared_ptr<std::shared_ptr<core::BrokenPromise>> e = std::make_shared<std::shared_ptr<core::BrokenPromise>>(nullptr);
    std::shared_ptr<bool> t3 = std::make_shared<bool>(false);
    std::shared_ptr<int32_t> t4 = std::make_shared<int32_t>(0);
    std::shared_ptr<std::shared_ptr<core::Promise<int32_t>>> awaited = std::make_shared<std::shared_ptr<core::Promise<int32_t>>>(nullptr);
    auto convertedCoroutine = [=](std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> generator) -> std::shared_ptr<core::GeneratorResult<std::shared_ptr<core::Empty>>> {
      while (true) {
        int32_t caseIndexLocal = (*caseIndex);
        *caseIndex = -1;
        switch (caseIndexLocal) {
          case 0:
            *awaited = soon(1);
            *caseIndex = 2;
            core::awake_upon((*awaited), generator);
            return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
          case 1:
            t2->endAwaiting((*e)->get_message());
            *caseIndex = -1;
            break;
          case 2: {
            auto Result = core::get_promise_result_sync((*awaited));
            if (Result.has_value()) {
              *t4 = *Result;
              *t3 = (*t4) == 1;
              if ((*t3)) {
                *caseIndex = 3;
              } else {
                *caseIndex = 4;
              }
            } else {
              std::shared_ptr<core::BrokenPromise> failure = Result.error();
              *e = failure;
              *caseIndex = 1;
              continue;
            }
            break;
          }
          case 3:
            t2->endAwaiting(nullptr);
            return core::doneResult();
          case 4:
            t->assert_(false, []() -> core::Expected<core::Str, core::Never> { return TEMPER_STR("unreached"); });
            t2->endAwaiting(nullptr);
            *caseIndex = -1;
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

void returnsInAHandler(std::shared_ptr<temper_std::Test> const & test) {
  std::shared_ptr<temper_std::Test> t = test;
  t->beginAwaiting();
  auto fn = [=]() -> std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> {
    std::shared_ptr<int32_t> caseIndex = std::make_shared<int32_t>(0);
    std::shared_ptr<int32_t> n = std::make_shared<int32_t>(0);
    std::shared_ptr<core::NullableParam<int32_t>> held = std::make_shared<core::NullableParam<int32_t>>(nullptr);
    std::shared_ptr<int32_t> m = std::make_shared<int32_t>(0);
    std::shared_ptr<core::NullableParam<int32_t>> held2 = std::make_shared<core::NullableParam<int32_t>>(nullptr);
    std::shared_ptr<std::shared_ptr<core::Promise<int32_t>>> awaited = std::make_shared<std::shared_ptr<core::Promise<int32_t>>>(nullptr);
    std::shared_ptr<std::shared_ptr<core::Promise<int32_t>>> awaited2 = std::make_shared<std::shared_ptr<core::Promise<int32_t>>>(nullptr);
    auto convertedCoroutine = [=](std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> generator) -> std::shared_ptr<core::GeneratorResult<std::shared_ptr<core::Empty>>> {
      while (true) {
        int32_t caseIndexLocal = (*caseIndex);
        *caseIndex = -1;
        switch (caseIndexLocal) {
          case 0:
            *held = nullptr;
            *caseIndex = 2;
            break;
          case 1:
            if ((*held) == nullptr) {
              t->endAwaiting(nullptr);
              return core::doneResult();
            } else {
              *n = (*held).value;
            }
            *held2 = nullptr;
            *caseIndex = 5;
            break;
          case 2:
            *awaited = soon(1);
            *caseIndex = 3;
            core::awake_upon((*awaited), generator);
            return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
          case 3: {
            auto Result = core::get_promise_result_sync((*awaited));
            if (Result.has_value()) {
              *held = *Result;
            } else {
              *caseIndex = 1;
              continue;
            }
            *caseIndex = 1;
            break;
          }
          case 4:
            if ((*held2) == nullptr) {
              t->endAwaiting(nullptr);
              return core::doneResult();
            } else {
              *m = (*held2).value;
            }
            test->assert_(false, [=]() -> core::Expected<core::Str, core::Never> { return "went on " + std::to_string((*n)) + " " + std::to_string((*m)); });
            t->endAwaiting(nullptr);
            return core::doneResult();
          case 5:
            *awaited2 = broken();
            *caseIndex = 6;
            core::awake_upon((*awaited2), generator);
            return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
          case 6: {
            auto Result2 = core::get_promise_result_sync((*awaited2));
            if (Result2.has_value()) {
              *held2 = *Result2;
            } else {
              *caseIndex = 4;
              continue;
            }
            *caseIndex = 4;
            break;
          }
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
            *sum = 0;
            *i = 0;
            *caseIndex = 1;
            break;
          case 1:
            if ((*i) < 4) {
              *caseIndex = 2;
            } else {
              *caseIndex = 3;
            }
            break;
          case 2:
            if ((*i) == 1) {
              *i = core::Int::add((*i), 1);
              *caseIndex = 1;
              continue;
            }
            if ((*i) == 3) {
              *caseIndex = 3;
              continue;
            }
            *caseIndex = 6;
            break;
          case 3:
            {
              *actual2 = (*sum);
              *expected2 = 2;
              test->assert_((*actual2) == (*expected2), [=]() -> core::Expected<core::Str, core::Never> { return "expected sum == (" + std::to_string((*expected2)) + ") not (" + std::to_string((*actual2)) + ")"; });
            }
            t->endAwaiting(nullptr);
            return core::doneResult();
          case 4:
            *k = -1;
            *caseIndex = 5;
            break;
          case 5:
            {
              *actual = (*k);
              *expected = (*i);
              bool boolean = (*actual) == (*expected);
              int32_t actual3 = (*actual);
              int32_t expected3 = (*expected);
              test->assert_(boolean, [=]() -> core::Expected<core::Str, core::Never> { return "expected k == (" + std::to_string(expected3) + ") not (" + std::to_string(actual3) + ")"; });
            }
            *sum = core::Int::add((*sum), (*k));
            *i = core::Int::add((*i), 1);
            *caseIndex = 1;
            break;
          case 6:
            *awaited = soon((*i));
            *caseIndex = 7;
            core::awake_upon((*awaited), generator);
            return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
          case 7: {
            auto Result = core::get_promise_result_sync((*awaited));
            if (Result.has_value()) {
              *k = *Result;
            } else {
              *caseIndex = 4;
              continue;
            }
            *caseIndex = 5;
            break;
          }
          default:
            return core::doneResult();
        }
      }
    };
    return core::safe_adapt_generator_fn<std::shared_ptr<core::Empty>>(convertedCoroutine);
  };
  core::async_run(fn);
}

void failsAfterAnAwait(std::shared_ptr<temper_std::Test> const & test) {
  std::shared_ptr<temper_std::Test> t = test;
  t->beginAwaiting();
  auto fn = [=]() -> std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> {
    std::shared_ptr<int32_t> caseIndex = std::make_shared<int32_t>(0);
    std::shared_ptr<int32_t> n = std::make_shared<int32_t>(0);
    std::shared_ptr<std::shared_ptr<core::BrokenPromise>> e = std::make_shared<std::shared_ptr<core::BrokenPromise>>(nullptr);
    std::shared_ptr<std::shared_ptr<core::Promise<int32_t>>> awaited = std::make_shared<std::shared_ptr<core::Promise<int32_t>>>(nullptr);
    auto convertedCoroutine = [=](std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> generator) -> std::shared_ptr<core::GeneratorResult<std::shared_ptr<core::Empty>>> {
      while (true) {
        int32_t caseIndexLocal = (*caseIndex);
        *caseIndex = -1;
        switch (caseIndexLocal) {
          case 0:
            *awaited = soon(1);
            *caseIndex = 2;
            core::awake_upon((*awaited), generator);
            return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
          case 1:
            t->endAwaiting((*e)->get_message());
            *caseIndex = -1;
            break;
          case 2: {
            auto Result = core::get_promise_result_sync((*awaited));
            if (Result.has_value()) {
              *n = *Result;
              test->assert_((*n) == 2, [=]() -> core::Expected<core::Str, core::Never> { return "own await got " + std::to_string((*n)); });
              t->endAwaiting(nullptr);
            } else {
              std::shared_ptr<core::BrokenPromise> failure = Result.error();
              *e = failure;
              *caseIndex = 1;
              continue;
            }
            *caseIndex = -1;
            break;
          }
          default:
            return core::doneResult();
        }
      }
    };
    return core::safe_adapt_generator_fn<std::shared_ptr<core::Empty>>(convertedCoroutine);
  };
  core::async_run(fn);
}

void failsHardAfterAnAwait(std::shared_ptr<temper_std::Test> const & test) {
  std::shared_ptr<temper_std::Test> t = test;
  t->beginAwaiting();
  auto fn = [=]() -> std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> {
    std::shared_ptr<int32_t> caseIndex = std::make_shared<int32_t>(0);
    std::shared_ptr<int32_t> n = std::make_shared<int32_t>(0);
    std::shared_ptr<std::shared_ptr<core::BrokenPromise>> e = std::make_shared<std::shared_ptr<core::BrokenPromise>>(nullptr);
    std::shared_ptr<std::shared_ptr<core::Promise<int32_t>>> awaited = std::make_shared<std::shared_ptr<core::Promise<int32_t>>>(nullptr);
    auto convertedCoroutine = [=](std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> generator) -> std::shared_ptr<core::GeneratorResult<std::shared_ptr<core::Empty>>> {
      while (true) {
        int32_t caseIndexLocal = (*caseIndex);
        *caseIndex = -1;
        switch (caseIndexLocal) {
          case 0:
            *awaited = soon(1);
            *caseIndex = 2;
            core::awake_upon((*awaited), generator);
            return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
          case 1:
            t->endAwaiting((*e)->get_message());
            *caseIndex = -1;
            break;
          case 2: {
            auto Result = core::get_promise_result_sync((*awaited));
            if (Result.has_value()) {
              *n = *Result;
              test->assertHard((*n) == 2, [=]() -> core::Expected<core::Str, core::Never> { return "own hard got " + std::to_string((*n)); });
              test->assert_(false, []() -> core::Expected<core::Str, core::Never> { return TEMPER_STR("went on"); });
              t->endAwaiting(nullptr);
            } else {
              std::shared_ptr<core::BrokenPromise> failure = Result.error();
              *e = failure;
              *caseIndex = 1;
              continue;
            }
            *caseIndex = -1;
            break;
          }
          default:
            return core::doneResult();
        }
      }
    };
    return core::safe_adapt_generator_fn<std::shared_ptr<core::Empty>>(convertedCoroutine);
  };
  core::async_run(fn);
}

void awaitsABrokenPromise(std::shared_ptr<temper_std::Test> const & test) {
  std::shared_ptr<temper_std::Test> t = test;
  t->beginAwaiting();
  auto fn = [=]() -> std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> {
    std::shared_ptr<int32_t> caseIndex = std::make_shared<int32_t>(0);
    std::shared_ptr<std::shared_ptr<core::BrokenPromise>> e = std::make_shared<std::shared_ptr<core::BrokenPromise>>(nullptr);
    std::shared_ptr<std::shared_ptr<core::Promise<int32_t>>> awaited = std::make_shared<std::shared_ptr<core::Promise<int32_t>>>(nullptr);
    auto convertedCoroutine = [=](std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> generator) -> std::shared_ptr<core::GeneratorResult<std::shared_ptr<core::Empty>>> {
      while (true) {
        int32_t caseIndexLocal = (*caseIndex);
        *caseIndex = -1;
        switch (caseIndexLocal) {
          case 0:
            *awaited = broken();
            *caseIndex = 2;
            core::awake_upon((*awaited), generator);
            return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
          case 1:
            t->endAwaiting((*e)->get_message());
            *caseIndex = -1;
            break;
          case 2: {
            auto Result = core::get_promise_result_sync((*awaited));
            if (Result.has_value()) {
              test->assert_(false, []() -> core::Expected<core::Str, core::Never> { return TEMPER_STR("went on"); });
              t->endAwaiting(nullptr);
            } else {
              std::shared_ptr<core::BrokenPromise> failure = Result.error();
              *e = failure;
              *caseIndex = 1;
              continue;
            }
            *caseIndex = -1;
            break;
          }
          default:
            return core::doneResult();
        }
      }
    };
    return core::safe_adapt_generator_fn<std::shared_ptr<core::Empty>>(convertedCoroutine);
  };
  core::async_run(fn);
}

void throwsAfterAnAwait(std::shared_ptr<temper_std::Test> const & test) {
  std::shared_ptr<temper_std::Test> t = test;
  t->beginAwaiting();
  auto fn = [=]() -> std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> {
    std::shared_ptr<int32_t> caseIndex = std::make_shared<int32_t>(0);
    std::shared_ptr<int32_t> n = std::make_shared<int32_t>(0);
    std::shared_ptr<std::shared_ptr<core::Failure>> e = std::make_shared<std::shared_ptr<core::Failure>>(nullptr);
    std::shared_ptr<std::shared_ptr<core::Promise<int32_t>>> awaited = std::make_shared<std::shared_ptr<core::Promise<int32_t>>>(nullptr);
    auto convertedCoroutine = [=](std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> generator) -> std::shared_ptr<core::GeneratorResult<std::shared_ptr<core::Empty>>> {
      while (true) {
        int32_t caseIndexLocal = (*caseIndex);
        *caseIndex = -1;
        switch (caseIndexLocal) {
          case 0:
            *awaited = soon(1);
            *caseIndex = 2;
            core::awake_upon((*awaited), generator);
            return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
          case 1:
            t->endAwaiting((*e)->get_message());
            *caseIndex = -1;
            break;
          case 2: {
            auto result = [&]() -> core::Expected<void, std::shared_ptr<core::Failure>> {
              auto Result = core::get_promise_result_sync((*awaited));
              if (!Result.has_value()) {
                return core::unexpected(Result.error());
              }
              *n = *Result;
              auto openResult = open((*n));
              if (!openResult.has_value()) {
                return core::unexpected(openResult.error());
              }
              test->assert_(false, []() -> core::Expected<core::Str, core::Never> { return TEMPER_STR("went on"); });
              t->endAwaiting(nullptr);
              return {};
            }();
            if (!result.has_value()) {
              std::shared_ptr<core::Failure> failure = result.error();
              *e = failure;
              *caseIndex = 1;
              continue;
            }
            *caseIndex = -1;
            break;
          }
          default:
            return core::doneResult();
        }
      }
    };
    return core::safe_adapt_generator_fn<std::shared_ptr<core::Empty>>(convertedCoroutine);
  };
  core::async_run(fn);
}

void neverEnds(std::shared_ptr<temper_std::Test> const & test) {
  std::shared_ptr<temper_std::Test> t = test;
  t->beginAwaiting();
  auto fn = [=]() -> std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> {
    std::shared_ptr<int32_t> caseIndex = std::make_shared<int32_t>(0);
    std::shared_ptr<std::shared_ptr<core::BrokenPromise>> e = std::make_shared<std::shared_ptr<core::BrokenPromise>>(nullptr);
    std::shared_ptr<std::shared_ptr<core::Promise<int32_t>>> awaited = std::make_shared<std::shared_ptr<core::Promise<int32_t>>>(nullptr);
    auto convertedCoroutine = [=](std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> generator) -> std::shared_ptr<core::GeneratorResult<std::shared_ptr<core::Empty>>> {
      while (true) {
        int32_t caseIndexLocal = (*caseIndex);
        *caseIndex = -1;
        switch (caseIndexLocal) {
          case 0:
            *awaited = core::getpromise(core::PromiseBuilderNs::make<int32_t>());
            *caseIndex = 2;
            core::awake_upon((*awaited), generator);
            return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
          case 1:
            t->endAwaiting((*e)->get_message());
            *caseIndex = -1;
            break;
          case 2: {
            auto Result = core::get_promise_result_sync((*awaited));
            if (Result.has_value()) {
              test->assert_(false, []() -> core::Expected<core::Str, core::Never> { return TEMPER_STR("went on"); });
              t->endAwaiting(nullptr);
            } else {
              std::shared_ptr<core::BrokenPromise> failure = Result.error();
              *e = failure;
              *caseIndex = 1;
              continue;
            }
            *caseIndex = -1;
            break;
          }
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
#include "temper-core/stack_trace.hpp"

int main() {
  temper::core::install_stack_traces();
  test_async::global_init_init();
}

// test.cpp
#include "test-async/init.hpp"
#include "temper-core/test_main.hpp"
#include <temper-core/str.hpp>
#include <temper-core/base_types.hpp>
#include <string>

int main() {
  temper::core::install_stack_traces();
  test_async::global_init_init();
  temper_std::global_init_testing();
  return temper::core::run_tests({
      {"fails in an async block", [] {
        auto test = temper_std::Test::make();
        test_async::failsInAnAsyncBlock(test);
        test->finishAwaiting();
        auto messages = test->messagesCombined();
        return temper::core::TestOutcome{
            test->get_passing(),
            temper::core::is_null(messages) ? std::string() : temper::core::Str(messages).str()};
      }},
      {"passes in an async block", [] {
        auto test = temper_std::Test::make();
        test_async::passesInAnAsyncBlock(test);
        test->finishAwaiting();
        auto messages = test->messagesCombined();
        return temper::core::TestOutcome{
            test->get_passing(),
            temper::core::is_null(messages) ? std::string() : temper::core::Str(messages).str()};
      }},
      {"fails in a later turn", [] {
        auto test = temper_std::Test::make();
        test_async::failsInALaterTurn(test);
        test->finishAwaiting();
        auto messages = test->messagesCombined();
        return temper::core::TestOutcome{
            test->get_passing(),
            temper::core::is_null(messages) ? std::string() : temper::core::Str(messages).str()};
      }},
      {"passes after a later turn", [] {
        auto test = temper_std::Test::make();
        test_async::passesAfterALaterTurn(test);
        test->finishAwaiting();
        auto messages = test->messagesCombined();
        return temper::core::TestOutcome{
            test->get_passing(),
            temper::core::is_null(messages) ? std::string() : temper::core::Str(messages).str()};
      }},
      {"fails hard in an async block", [] {
        auto test = temper_std::Test::make();
        test_async::failsHardInAnAsyncBlock(test);
        test->finishAwaiting();
        auto messages = test->messagesCombined();
        return temper::core::TestOutcome{
            test->get_passing(),
            temper::core::is_null(messages) ? std::string() : temper::core::Str(messages).str()};
      }},
      {"dies in an async block", [] {
        auto test = temper_std::Test::make();
        test_async::diesInAnAsyncBlock(test);
        test->finishAwaiting();
        auto messages = test->messagesCombined();
        return temper::core::TestOutcome{
            test->get_passing(),
            temper::core::is_null(messages) ? std::string() : temper::core::Str(messages).str()};
      }},
      {"passes after", [] {
        auto test = temper_std::Test::make();
        test_async::passesAfter(test);
        test->finishAwaiting();
        auto messages = test->messagesCombined();
        return temper::core::TestOutcome{
            test->get_passing(),
            temper::core::is_null(messages) ? std::string() : temper::core::Str(messages).str()};
      }},
      {"waits on nothing", [] {
        auto test = temper_std::Test::make();
        test_async::waitsOnNothing(test);
        test->finishAwaiting();
        auto messages = test->messagesCombined();
        return temper::core::TestOutcome{
            test->get_passing(),
            temper::core::is_null(messages) ? std::string() : temper::core::Str(messages).str()};
      }},
      {"own failure wins", [] {
        auto test = temper_std::Test::make();
        test_async::ownFailureWins(test);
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
      {"returns in a handler", [] {
        auto test = temper_std::Test::make();
        test_async::returnsInAHandler(test);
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
      {"fails after an await", [] {
        auto test = temper_std::Test::make();
        test_async::failsAfterAnAwait(test);
        test->finishAwaiting();
        auto messages = test->messagesCombined();
        return temper::core::TestOutcome{
            test->get_passing(),
            temper::core::is_null(messages) ? std::string() : temper::core::Str(messages).str()};
      }},
      {"fails hard after an await", [] {
        auto test = temper_std::Test::make();
        test_async::failsHardAfterAnAwait(test);
        test->finishAwaiting();
        auto messages = test->messagesCombined();
        return temper::core::TestOutcome{
            test->get_passing(),
            temper::core::is_null(messages) ? std::string() : temper::core::Str(messages).str()};
      }},
      {"awaits a broken promise", [] {
        auto test = temper_std::Test::make();
        test_async::awaitsABrokenPromise(test);
        test->finishAwaiting();
        auto messages = test->messagesCombined();
        return temper::core::TestOutcome{
            test->get_passing(),
            temper::core::is_null(messages) ? std::string() : temper::core::Str(messages).str()};
      }},
      {"throws after an await", [] {
        auto test = temper_std::Test::make();
        test_async::throwsAfterAnAwait(test);
        test->finishAwaiting();
        auto messages = test->messagesCombined();
        return temper::core::TestOutcome{
            test->get_passing(),
            temper::core::is_null(messages) ? std::string() : temper::core::Str(messages).str()};
      }},
      {"never ends", [] {
        auto test = temper_std::Test::make();
        test_async::neverEnds(test);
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

# Stack traces for the programs, not the library (temper-core/stack_trace.hpp).
include(${CMAKE_CURRENT_SOURCE_DIR}/../temper-core/stack_trace.cmake)
add_executable(test-async-main main.cpp)
target_link_libraries(test-async-main PRIVATE test-async)
temper_stack_traces(test-async-main)

if(EXISTS ${CMAKE_CURRENT_SOURCE_DIR}/../std/CMakeLists.txt)
  if(NOT TARGET std)
    add_subdirectory(${CMAKE_CURRENT_SOURCE_DIR}/../std ${CMAKE_CURRENT_BINARY_DIR}/std)
  endif()
  add_executable(test-async-test test.cpp init.cpp)
  target_compile_definitions(test-async-test PRIVATE TEMPER_TESTS)
  target_include_directories(test-async-test PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/..)
  target_link_libraries(test-async-test PRIVATE Threads::Threads std)
  temper_stack_traces(test-async-test)
endif()

