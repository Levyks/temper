// init.hpp
#pragma once

#include <temper-core/any_value.hpp>
#include <temper-core/str.hpp>
#include <temper-core/promise.hpp>
#include <temper-core/failure.hpp>
#include <cstdint>
#include <memory>

namespace async_functions {

// Runs the module's top level, once. Exported functions, constructors,
// static functions, and accessors run it first, so calling it is
// optional.
void global_init_init();

struct Port;
struct AskError;
struct Negative;
struct Doubler;
struct Source;
struct Fixed;
struct Asked;

struct Port : public virtual temper::core::AnyValueBase {
  virtual std::shared_ptr<temper::core::Promise<int32_t>> ask(int32_t n) = 0;
};

struct AskError : public virtual temper::core::Failure {};

struct Negative : public virtual AskError {
  int32_t n;
  static std::shared_ptr<Negative> make(int32_t n);
  temper::core::Str get_message() const override;
  int32_t get_n() const;
};

struct Doubler : public virtual Port {
  int32_t calls;
  static std::shared_ptr<Doubler> make();
  std::shared_ptr<temper::core::Promise<int32_t>> ask(int32_t n) override;
  int32_t get_calls();
};

struct Source : public virtual temper::core::AnyValueBase {};

struct Fixed : public virtual Source {
  int32_t n;
  static std::shared_ptr<Fixed> make(int32_t n);
  int32_t get_n() const;
};

struct Asked : public virtual Source {
  int32_t n;
  static std::shared_ptr<Asked> make(int32_t n);
  int32_t get_n() const;
};

std::shared_ptr<temper::core::Promise<int32_t>> askTwice(std::shared_ptr<Port> const & port, int32_t n);

}  // namespace async_functions

// init.cpp
#include <async-functions/init.hpp>

#include <temper-core/nullable_param.hpp>
#include <temper-core/base_types.hpp>
#include <temper-core/list.hpp>
#include <temper-core/module_init.hpp>
#include <temper-core/casting.hpp>
#include <temper-core/int.hpp>
#include <temper-core/console.hpp>
#include <temper-core/generator.hpp>
#include <temper-core/expected.hpp>
#include <string>
#include <vector>

namespace async_functions {

namespace core = temper::core;

namespace temper_globals {

static core::GlobalSlot<std::shared_ptr<core::Console::Type>> console;
static core::GlobalSlot<std::shared_ptr<Doubler>> doubler;

}  // namespace temper_globals

std::shared_ptr<Negative> Negative::make(int32_t n) {
  global_init_init();
  std::shared_ptr<Negative> self = std::make_shared<Negative>();
  self->n = n;
  return self;
}

core::Str Negative::get_message() const {
  return "negative (n: " + std::to_string(this->n) + ")";
}

int32_t Negative::get_n() const {
  return this->n;
}

std::shared_ptr<Doubler> Doubler::make() {
  global_init_init();
  std::shared_ptr<Doubler> self = std::make_shared<Doubler>();
  self->calls = 0;
  return self;
}

std::shared_ptr<core::Promise<int32_t>> Doubler::ask(int32_t n) {
  std::shared_ptr<Doubler> self = std::shared_ptr<Doubler>(shared_from_this(), this);
  std::shared_ptr<core::PromiseBuilder<int32_t>> done = core::PromiseBuilderNs::make<int32_t>();
  auto fn = [=]() -> std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> {
    std::shared_ptr<int32_t> caseIndex = std::make_shared<int32_t>(0);
    std::shared_ptr<int32_t> value = std::make_shared<int32_t>(0);
    auto convertedCoroutine = [=](std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>>) -> std::shared_ptr<core::GeneratorResult<std::shared_ptr<core::Empty>>> {
      int32_t caseIndexLocal = (*caseIndex);
      *caseIndex = -1;
      switch (caseIndexLocal) {
        case 0: {
          auto result = [&]() -> core::Expected<void, std::shared_ptr<Negative>> {
            self->calls = core::Int::add(self->calls, 1);
            if (n < 0) {
              return core::unexpected(Negative::make(n));
            }
            *value = core::Int::mul(n, 2);
            core::complete(done, (*value));
            return {};
          }();
          if (!result.has_value()) {
            std::shared_ptr<Negative> e = result.error();
            core::breakwith(done, core::to_base<core::Failure>(e));
          }
          return core::doneResult();
        }
        default:
          return core::doneResult();
      }
    };
    return core::safe_adapt_generator_fn<std::shared_ptr<core::Empty>>(convertedCoroutine);
  };
  core::async_run(fn);
  return core::getpromise(done);
}

int32_t Doubler::get_calls() {
  return this->calls;
}

std::shared_ptr<core::Promise<int32_t>> askTwice(std::shared_ptr<Port> const & port, int32_t n) {
  global_init_init();
  std::shared_ptr<core::PromiseBuilder<int32_t>> done = core::PromiseBuilderNs::make<int32_t>();
  auto fn = [=]() -> std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> {
    std::shared_ptr<int32_t> caseIndex = std::make_shared<int32_t>(0);
    std::shared_ptr<int32_t> value = std::make_shared<int32_t>(0);
    std::shared_ptr<int32_t> first = std::make_shared<int32_t>(0);
    std::shared_ptr<std::shared_ptr<core::BrokenPromise>> e = std::make_shared<std::shared_ptr<core::BrokenPromise>>(nullptr);
    std::shared_ptr<std::shared_ptr<core::Promise<int32_t>>> awaited = std::make_shared<std::shared_ptr<core::Promise<int32_t>>>(nullptr);
    std::shared_ptr<std::shared_ptr<core::Promise<int32_t>>> awaited2 = std::make_shared<std::shared_ptr<core::Promise<int32_t>>>(nullptr);
    auto convertedCoroutine = [=](std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> generator) -> std::shared_ptr<core::GeneratorResult<std::shared_ptr<core::Empty>>> {
      while (true) {
        int32_t caseIndexLocal = (*caseIndex);
        *caseIndex = -1;
        switch (caseIndexLocal) {
          case 0:
            *awaited = port->ask(n);
            *caseIndex = 2;
            core::awake_upon((*awaited), generator);
            return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
          case 1:
            core::breakwith(done, core::to_base<core::Failure>((*e)));
            *caseIndex = -1;
            break;
          case 2: {
            auto Result = core::get_promise_result_sync((*awaited));
            if (Result.has_value()) {
              *first = *Result;
              *awaited2 = port->ask((*first));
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
              *value = *Result2;
              core::complete(done, (*value));
            } else {
              std::shared_ptr<core::BrokenPromise> failure = Result2.error();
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
  return core::getpromise(done);
}

static std::shared_ptr<core::Promise<core::Str>> describe(std::shared_ptr<Port> const & port, int32_t n) {
  std::shared_ptr<core::PromiseBuilder<core::Str>> done = core::PromiseBuilderNs::make<core::Str>();
  auto fn = [=]() -> std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> {
    std::shared_ptr<int32_t> caseIndex = std::make_shared<int32_t>(0);
    std::shared_ptr<int32_t> r = std::make_shared<int32_t>(0);
    std::shared_ptr<std::shared_ptr<core::Promise<int32_t>>> awaited = std::make_shared<std::shared_ptr<core::Promise<int32_t>>>(nullptr);
    auto convertedCoroutine = [=](std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> generator) -> std::shared_ptr<core::GeneratorResult<std::shared_ptr<core::Empty>>> {
      while (true) {
        int32_t caseIndexLocal = (*caseIndex);
        *caseIndex = -1;
        switch (caseIndexLocal) {
          case 0:
            if (n == 0) {
              core::complete(done, TEMPER_STR("zero"));
              return core::doneResult();
            }
            *caseIndex = 3;
            break;
          case 1:
            *r = -1;
            *caseIndex = 2;
            break;
          case 2:
            if ((*r) < 0) {
              core::complete(done, TEMPER_STR("failed"));
              return core::doneResult();
            } else {
              core::complete(done, core::Str("got " + std::to_string((*r))));
              return core::doneResult();
            }
          case 3:
            *awaited = port->ask(n);
            *caseIndex = 4;
            core::awake_upon((*awaited), generator);
            return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
          case 4: {
            auto Result = core::get_promise_result_sync((*awaited));
            if (Result.has_value()) {
              *r = *Result;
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
  return core::getpromise(done);
}

std::shared_ptr<Fixed> Fixed::make(int32_t n) {
  std::shared_ptr<Fixed> self = std::make_shared<Fixed>();
  self->n = n;
  return self;
}

int32_t Fixed::get_n() const {
  return this->n;
}

std::shared_ptr<Asked> Asked::make(int32_t n) {
  std::shared_ptr<Asked> self = std::make_shared<Asked>();
  self->n = n;
  return self;
}

int32_t Asked::get_n() const {
  return this->n;
}

static std::shared_ptr<core::Promise<int32_t>> read(std::shared_ptr<Source> const & source, std::shared_ptr<Port> const & port) {
  std::shared_ptr<core::PromiseBuilder<int32_t>> done = core::PromiseBuilderNs::make<int32_t>();
  auto fn = [=]() -> std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> {
    std::shared_ptr<int32_t> caseIndex = std::make_shared<int32_t>(0);
    std::shared_ptr<int32_t> value = std::make_shared<int32_t>(0);
    std::shared_ptr<std::shared_ptr<core::BrokenPromise>> e = std::make_shared<std::shared_ptr<core::BrokenPromise>>(nullptr);
    std::shared_ptr<int32_t> t = std::make_shared<int32_t>(0);
    std::shared_ptr<std::shared_ptr<core::Promise<int32_t>>> awaited = std::make_shared<std::shared_ptr<core::Promise<int32_t>>>(nullptr);
    auto convertedCoroutine = [=](std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> generator) -> std::shared_ptr<core::GeneratorResult<std::shared_ptr<core::Empty>>> {
      while (true) {
        int32_t caseIndexLocal = (*caseIndex);
        *caseIndex = -1;
        switch (caseIndexLocal) {
          case 0:
            if (dynamic_cast<Asked const *>(source.get()) != nullptr) {
              *caseIndex = 2;
            } else {
              *caseIndex = 4;
            }
            break;
          case 1:
            core::breakwith(done, core::to_base<core::Failure>((*e)));
            *caseIndex = -1;
            break;
          case 2:
            *awaited = port->ask(core::checked_cast<Asked>(source)->n);
            *caseIndex = 5;
            core::awake_upon((*awaited), generator);
            return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
          case 3:
            core::complete(done, (*value));
            *caseIndex = -1;
            break;
          case 4:
            *value = dynamic_cast<Fixed const *>(source.get()) != nullptr ? core::checked_cast<Fixed>(source)->n : core::panic<int32_t>();
            *caseIndex = 3;
            break;
          case 5: {
            auto Result = core::get_promise_result_sync((*awaited));
            if (Result.has_value()) {
              *t = *Result;
              core::complete(done, (*t));
            } else {
              std::shared_ptr<core::BrokenPromise> failure = Result.error();
              *e = failure;
              *caseIndex = 1;
              continue;
            }
            return core::doneResult();
          }
          default:
            return core::doneResult();
        }
      }
    };
    return core::safe_adapt_generator_fn<std::shared_ptr<core::Empty>>(convertedCoroutine);
  };
  core::async_run(fn);
  return core::getpromise(done);
}

static std::shared_ptr<core::Promise<int32_t>> total(std::shared_ptr<Port> const & port) {
  std::shared_ptr<core::PromiseBuilder<int32_t>> done = core::PromiseBuilderNs::make<int32_t>();
  auto fn = [=]() -> std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> {
    std::shared_ptr<int32_t> caseIndex = std::make_shared<int32_t>(0);
    std::shared_ptr<int32_t> value = std::make_shared<int32_t>(0);
    std::shared_ptr<int32_t> sum = std::make_shared<int32_t>(0);
    std::shared_ptr<int32_t> i = std::make_shared<int32_t>(0);
    std::shared_ptr<int32_t> one = std::make_shared<int32_t>(0);
    std::shared_ptr<std::shared_ptr<core::BrokenPromise>> e = std::make_shared<std::shared_ptr<core::BrokenPromise>>(nullptr);
    std::shared_ptr<std::shared_ptr<core::Promise<int32_t>>> awaited = std::make_shared<std::shared_ptr<core::Promise<int32_t>>>(nullptr);
    auto convertedCoroutine = [=](std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> generator) -> std::shared_ptr<core::GeneratorResult<std::shared_ptr<core::Empty>>> {
      while (true) {
        int32_t caseIndexLocal = (*caseIndex);
        *caseIndex = -1;
        switch (caseIndexLocal) {
          case 0:
            *sum = 0;
            *i = 0;
            *caseIndex = 2;
            break;
          case 1:
            core::breakwith(done, core::to_base<core::Failure>((*e)));
            *caseIndex = -1;
            break;
          case 2:
            if ((*i) < 4) {
              *caseIndex = 3;
            } else {
              *caseIndex = 4;
            }
            break;
          case 3:
            if ((*i) == 2) {
              *caseIndex = 5;
            } else {
              *caseIndex = 6;
            }
            break;
          case 4:
            *value = (*sum);
            core::complete(done, (*value));
            *caseIndex = -1;
            break;
          case 5:
            *i = core::Int::add((*i), 1);
            *caseIndex = 2;
            break;
          case 6:
            *awaited = port->ask((*i));
            *caseIndex = 7;
            core::awake_upon((*awaited), generator);
            return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
          case 7: {
            auto Result = core::get_promise_result_sync((*awaited));
            if (Result.has_value()) {
              *one = *Result;
              *sum = core::Int::add((*sum), (*one));
              *i = core::Int::add((*i), 1);
            } else {
              std::shared_ptr<core::BrokenPromise> failure = Result.error();
              *e = failure;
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
  return core::getpromise(done);
}

template <class T>
static std::shared_ptr<core::Promise<T>> later(T x) {
  std::shared_ptr<core::PromiseBuilder<T>> done = core::PromiseBuilderNs::make<T>();
  auto fn = [=]() -> std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> {
    std::shared_ptr<int32_t> caseIndex = std::make_shared<int32_t>(0);
    std::shared_ptr<core::Nullable<T>> value = std::make_shared<core::Nullable<T>>(nullptr);
    auto convertedCoroutine = [=](std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>>) -> std::shared_ptr<core::GeneratorResult<std::shared_ptr<core::Empty>>> {
      int32_t caseIndexLocal = (*caseIndex);
      *caseIndex = -1;
      switch (caseIndexLocal) {
        case 0:
          *value = x;
          core::complete(done, core::value_of<T>((*value)));
          return core::doneResult();
        default:
          return core::doneResult();
      }
    };
    return core::safe_adapt_generator_fn<std::shared_ptr<core::Empty>>(convertedCoroutine);
  };
  core::async_run(fn);
  return core::getpromise(done);
}

static std::shared_ptr<core::Promise<int32_t>> deep(std::shared_ptr<Port> const & port) {
  std::shared_ptr<core::PromiseBuilder<int32_t>> done = core::PromiseBuilderNs::make<int32_t>();
  auto fn = [=]() -> std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> {
    std::shared_ptr<int32_t> caseIndex = std::make_shared<int32_t>(0);
    std::shared_ptr<int32_t> value = std::make_shared<int32_t>(0);
    std::shared_ptr<std::shared_ptr<core::BrokenPromise>> e = std::make_shared<std::shared_ptr<core::BrokenPromise>>(nullptr);
    std::shared_ptr<std::shared_ptr<core::Promise<int32_t>>> awaited = std::make_shared<std::shared_ptr<core::Promise<int32_t>>>(nullptr);
    auto convertedCoroutine = [=](std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> generator) -> std::shared_ptr<core::GeneratorResult<std::shared_ptr<core::Empty>>> {
      while (true) {
        int32_t caseIndexLocal = (*caseIndex);
        *caseIndex = -1;
        switch (caseIndexLocal) {
          case 0:
            *awaited = async_functions::askTwice(port, -7);
            *caseIndex = 2;
            core::awake_upon((*awaited), generator);
            return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
          case 1:
            core::breakwith(done, core::to_base<core::Failure>((*e)));
            *caseIndex = -1;
            break;
          case 2: {
            auto Result = core::get_promise_result_sync((*awaited));
            if (Result.has_value()) {
              *value = *Result;
              core::complete(done, (*value));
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
  return core::getpromise(done);
}

static core::Expected<int32_t, std::shared_ptr<Negative>> half(int32_t n) {
  if (n < 0) {
    return core::unexpected(Negative::make(n));
  }
  return n / 2;
}

static std::shared_ptr<core::Promise<int32_t>> halved(int32_t n) {
  std::shared_ptr<core::PromiseBuilder<int32_t>> done = core::PromiseBuilderNs::make<int32_t>();
  auto fn = [=]() -> std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> {
    std::shared_ptr<int32_t> caseIndex = std::make_shared<int32_t>(0);
    std::shared_ptr<int32_t> value = std::make_shared<int32_t>(0);
    auto convertedCoroutine = [=](std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>>) -> std::shared_ptr<core::GeneratorResult<std::shared_ptr<core::Empty>>> {
      int32_t caseIndexLocal = (*caseIndex);
      *caseIndex = -1;
      switch (caseIndexLocal) {
        case 0: {
          auto halfResult = half(n);
          if (halfResult.has_value()) {
            *value = *halfResult;
            core::complete(done, (*value));
          } else {
            std::shared_ptr<Negative> e = halfResult.error();
            core::breakwith(done, core::to_base<core::Failure>(e));
          }
          return core::doneResult();
        }
        default:
          return core::doneResult();
      }
    };
    return core::safe_adapt_generator_fn<std::shared_ptr<core::Empty>>(convertedCoroutine);
  };
  core::async_run(fn);
  return core::getpromise(done);
}

static std::shared_ptr<core::Promise<int32_t>> broken() {
  std::shared_ptr<core::PromiseBuilder<int32_t>> done = core::PromiseBuilderNs::make<int32_t>();
  core::breakpromise(done);
  return core::getpromise(done);
}

static std::shared_ptr<core::Promise<int32_t>> through() {
  std::shared_ptr<core::PromiseBuilder<int32_t>> done = core::PromiseBuilderNs::make<int32_t>();
  auto fn = [=]() -> std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> {
    std::shared_ptr<int32_t> caseIndex = std::make_shared<int32_t>(0);
    std::shared_ptr<int32_t> value = std::make_shared<int32_t>(0);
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
            core::breakwith(done, core::to_base<core::Failure>((*e)));
            *caseIndex = -1;
            break;
          case 2: {
            auto Result = core::get_promise_result_sync((*awaited));
            if (Result.has_value()) {
              *value = *Result;
              core::complete(done, (*value));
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
  return core::getpromise(done);
}

static core::Str why(std::shared_ptr<core::BrokenPromise> const & e) {
  std::shared_ptr<core::Failure> cause = e->get_cause();
  if (cause != nullptr && dynamic_cast<Negative const *>(cause.get()) != nullptr) {
    return "negative " + std::to_string(core::checked_cast<Negative>(cause)->n);
  } else {
    core::NullableParam<core::Str> subject = cause == nullptr ? nullptr : core::NullableParam<core::Str>(cause->get_message());
    if (subject == nullptr) {
      return TEMPER_STR("none");
    } else {
      return subject.value;
    }
  }
}

static std::shared_ptr<core::Promise<core::Str>> explain(std::shared_ptr<core::Promise<int32_t>> const & p) {
  std::shared_ptr<core::PromiseBuilder<core::Str>> done = core::PromiseBuilderNs::make<core::Str>();
  auto fn = [=]() -> std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> {
    std::shared_ptr<int32_t> caseIndex = std::make_shared<int32_t>(0);
    std::shared_ptr<core::Str> value = std::make_shared<core::Str>(core::Str());
    std::shared_ptr<std::shared_ptr<core::BrokenPromise>> e = std::make_shared<std::shared_ptr<core::BrokenPromise>>(nullptr);
    std::shared_ptr<int32_t> t = std::make_shared<int32_t>(0);
    std::shared_ptr<std::shared_ptr<core::Promise<int32_t>>> awaited = std::make_shared<std::shared_ptr<core::Promise<int32_t>>>(nullptr);
    auto convertedCoroutine = [=](std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> generator) -> std::shared_ptr<core::GeneratorResult<std::shared_ptr<core::Empty>>> {
      while (true) {
        int32_t caseIndexLocal = (*caseIndex);
        *caseIndex = -1;
        switch (caseIndexLocal) {
          case 0:
            *awaited = p;
            *caseIndex = 3;
            core::awake_upon((*awaited), generator);
            return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
          case 1:
            *value = async_functions::why((*e));
            *caseIndex = 2;
            break;
          case 2:
            core::complete(done, (*value));
            return core::doneResult();
          case 3: {
            auto Result = core::get_promise_result_sync((*awaited));
            if (Result.has_value()) {
              *t = *Result;
              *value = "gave " + std::to_string((*t));
            } else {
              std::shared_ptr<core::BrokenPromise> failure = Result.error();
              *e = failure;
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
  return core::getpromise(done);
}

static std::shared_ptr<core::Promise<std::shared_ptr<std::vector<int32_t>>>> search(std::shared_ptr<Port> const & port, int32_t n) {
  std::shared_ptr<core::PromiseBuilder<std::shared_ptr<std::vector<int32_t>>>> done = core::PromiseBuilderNs::make<std::shared_ptr<std::vector<int32_t>>>();
  auto fn = [=]() -> std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> {
    std::shared_ptr<int32_t> caseIndex = std::make_shared<int32_t>(0);
    std::shared_ptr<int32_t> i = std::make_shared<int32_t>(0);
    std::shared_ptr<int32_t> got = std::make_shared<int32_t>(0);
    std::shared_ptr<std::shared_ptr<core::Failure>> e = std::make_shared<std::shared_ptr<core::Failure>>(nullptr);
    std::shared_ptr<std::shared_ptr<core::Promise<int32_t>>> awaited = std::make_shared<std::shared_ptr<core::Promise<int32_t>>>(nullptr);
    auto convertedCoroutine = [=](std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> generator) -> std::shared_ptr<core::GeneratorResult<std::shared_ptr<core::Empty>>> {
      while (true) {
        int32_t caseIndexLocal = (*caseIndex);
        *caseIndex = -1;
        switch (caseIndexLocal) {
          case 0:
            *i = 1;
            *caseIndex = 2;
            break;
          case 1:
            core::breakwith(done, (*e));
            *caseIndex = -1;
            break;
          case 2:
            if ((*i) < 3) {
              *caseIndex = 3;
            } else {
              *caseIndex = 4;
            }
            break;
          case 3:
            *awaited = port->ask((*i));
            *caseIndex = 5;
            core::awake_upon((*awaited), generator);
            return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
          case 4: {
            auto result = [&]() -> core::Expected<void, std::shared_ptr<Negative>> {
              return core::unexpected(Negative::make(core::Int::neg(n)));
            }();
            if (!result.has_value()) {
              std::shared_ptr<Negative> failure = result.error();
              *e = core::to_base<core::Failure>(failure);
              *caseIndex = 1;
              continue;
            }
            break;
          }
          case 5: {
            auto Result = core::get_promise_result_sync((*awaited));
            if (Result.has_value()) {
              *got = *Result;
              if ((*got) == n) {
                *caseIndex = 6;
              } else {
                *caseIndex = 7;
              }
            } else {
              std::shared_ptr<core::BrokenPromise> failure = Result.error();
              *e = core::to_base<core::Failure>(failure);
              *caseIndex = 1;
              continue;
            }
            break;
          }
          case 6:
            core::complete(done, core::List::make<int32_t>((*i)));
            return core::doneResult();
          case 7:
            *i = core::Int::add((*i), 1);
            *caseIndex = 2;
            break;
          default:
            return core::doneResult();
        }
      }
    };
    return core::safe_adapt_generator_fn<std::shared_ptr<core::Empty>>(convertedCoroutine);
  };
  core::async_run(fn);
  return core::getpromise(done);
}

static core::Expected<std::shared_ptr<std::vector<int32_t>>, std::shared_ptr<Negative>> sure(int32_t n) {
  if (n > 0) {
    return core::List::make<int32_t>(n);
  }
  return core::unexpected(Negative::make(n));
}

static std::shared_ptr<core::Promise<int32_t>> found(std::shared_ptr<Port> const & port, int32_t n) {
  std::shared_ptr<core::PromiseBuilder<int32_t>> done = core::PromiseBuilderNs::make<int32_t>();
  auto fn = [=]() -> std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> {
    std::shared_ptr<int32_t> caseIndex = std::make_shared<int32_t>(0);
    std::shared_ptr<int32_t> value = std::make_shared<int32_t>(0);
    std::shared_ptr<std::shared_ptr<core::Failure>> cause = std::make_shared<std::shared_ptr<core::Failure>>(nullptr);
    std::shared_ptr<std::shared_ptr<core::BrokenPromise>> e = std::make_shared<std::shared_ptr<core::BrokenPromise>>(nullptr);
    std::shared_ptr<std::shared_ptr<std::vector<int32_t>>> t = std::make_shared<std::shared_ptr<std::vector<int32_t>>>(nullptr);
    std::shared_ptr<std::shared_ptr<core::Promise<std::shared_ptr<std::vector<int32_t>>>>> awaited = std::make_shared<std::shared_ptr<core::Promise<std::shared_ptr<std::vector<int32_t>>>>>(nullptr);
    auto convertedCoroutine = [=](std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> generator) -> std::shared_ptr<core::GeneratorResult<std::shared_ptr<core::Empty>>> {
      while (true) {
        int32_t caseIndexLocal = (*caseIndex);
        *caseIndex = -1;
        switch (caseIndexLocal) {
          case 0:
            *awaited = async_functions::search(port, n);
            *caseIndex = 3;
            core::awake_upon((*awaited), generator);
            return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
          case 1:
            *cause = (*e)->get_cause();
            *value = (*cause) != nullptr && dynamic_cast<Negative const *>((*cause).get()) != nullptr ? core::checked_cast<Negative>((*cause))->n : 0;
            *caseIndex = 2;
            break;
          case 2:
            core::complete(done, (*value));
            return core::doneResult();
          case 3: {
            auto Result = core::get_promise_result_sync((*awaited));
            if (Result.has_value()) {
              *t = *Result;
              *value = core::List::length<int32_t>((*t));
            } else {
              std::shared_ptr<core::BrokenPromise> failure = Result.error();
              *e = failure;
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
  return core::getpromise(done);
}

void global_init_init() {
  core::init_once([] {
    temper_globals::console.construct();
    temper_globals::doubler.construct();
    temper_globals::console.value = core::Console::get_console();
    temper_globals::doubler.value = Doubler::make();
    auto fn = []() -> std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> {
      std::shared_ptr<int32_t> caseIndex = std::make_shared<int32_t>(0);
      std::shared_ptr<int32_t> t = std::make_shared<int32_t>(0);
      std::shared_ptr<std::shared_ptr<core::Promise<int32_t>>> awaited = std::make_shared<std::shared_ptr<core::Promise<int32_t>>>(nullptr);
      std::shared_ptr<int32_t> t2 = std::make_shared<int32_t>(0);
      std::shared_ptr<std::shared_ptr<core::Promise<int32_t>>> awaited2 = std::make_shared<std::shared_ptr<core::Promise<int32_t>>>(nullptr);
      std::shared_ptr<core::Str> t3 = std::make_shared<core::Str>(core::Str());
      std::shared_ptr<std::shared_ptr<core::Promise<core::Str>>> awaited3 = std::make_shared<std::shared_ptr<core::Promise<core::Str>>>(nullptr);
      std::shared_ptr<core::Str> t4 = std::make_shared<core::Str>(core::Str());
      std::shared_ptr<std::shared_ptr<core::Promise<core::Str>>> awaited4 = std::make_shared<std::shared_ptr<core::Promise<core::Str>>>(nullptr);
      std::shared_ptr<core::Str> t5 = std::make_shared<core::Str>(core::Str());
      std::shared_ptr<std::shared_ptr<core::Promise<core::Str>>> awaited5 = std::make_shared<std::shared_ptr<core::Promise<core::Str>>>(nullptr);
      std::shared_ptr<int32_t> t6 = std::make_shared<int32_t>(0);
      std::shared_ptr<std::shared_ptr<core::Promise<int32_t>>> awaited6 = std::make_shared<std::shared_ptr<core::Promise<int32_t>>>(nullptr);
      std::shared_ptr<int32_t> t7 = std::make_shared<int32_t>(0);
      std::shared_ptr<std::shared_ptr<core::Promise<int32_t>>> awaited7 = std::make_shared<std::shared_ptr<core::Promise<int32_t>>>(nullptr);
      std::shared_ptr<int32_t> t8 = std::make_shared<int32_t>(0);
      std::shared_ptr<std::shared_ptr<core::Promise<int32_t>>> awaited8 = std::make_shared<std::shared_ptr<core::Promise<int32_t>>>(nullptr);
      std::shared_ptr<core::Str> t9 = std::make_shared<core::Str>(core::Str());
      std::shared_ptr<std::shared_ptr<core::Promise<core::Str>>> awaited9 = std::make_shared<std::shared_ptr<core::Promise<core::Str>>>(nullptr);
      std::shared_ptr<core::Str> t10 = std::make_shared<core::Str>(core::Str());
      std::shared_ptr<std::shared_ptr<core::Promise<core::Str>>> awaited10 = std::make_shared<std::shared_ptr<core::Promise<core::Str>>>(nullptr);
      std::shared_ptr<core::Str> t11 = std::make_shared<core::Str>(core::Str());
      std::shared_ptr<std::shared_ptr<core::Promise<core::Str>>> awaited11 = std::make_shared<std::shared_ptr<core::Promise<core::Str>>>(nullptr);
      std::shared_ptr<core::Str> t12 = std::make_shared<core::Str>(core::Str());
      std::shared_ptr<std::shared_ptr<core::Promise<core::Str>>> awaited12 = std::make_shared<std::shared_ptr<core::Promise<core::Str>>>(nullptr);
      std::shared_ptr<core::Str> t13 = std::make_shared<core::Str>(core::Str());
      std::shared_ptr<std::shared_ptr<core::Promise<core::Str>>> awaited13 = std::make_shared<std::shared_ptr<core::Promise<core::Str>>>(nullptr);
      std::shared_ptr<core::Str> t14 = std::make_shared<core::Str>(core::Str());
      std::shared_ptr<std::shared_ptr<core::Promise<core::Str>>> awaited14 = std::make_shared<std::shared_ptr<core::Promise<core::Str>>>(nullptr);
      std::shared_ptr<int32_t> t15 = std::make_shared<int32_t>(0);
      std::shared_ptr<std::shared_ptr<core::Promise<int32_t>>> awaited15 = std::make_shared<std::shared_ptr<core::Promise<int32_t>>>(nullptr);
      std::shared_ptr<int32_t> t16 = std::make_shared<int32_t>(0);
      std::shared_ptr<std::shared_ptr<core::Promise<int32_t>>> awaited16 = std::make_shared<std::shared_ptr<core::Promise<int32_t>>>(nullptr);
      auto convertedCoroutine = [=](std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> generator) -> std::shared_ptr<core::GeneratorResult<std::shared_ptr<core::Empty>>> {
        while (true) {
          int32_t caseIndexLocal = (*caseIndex);
          *caseIndex = -1;
          switch (caseIndexLocal) {
            case 0:
              *awaited = async_functions::askTwice(core::to_base<Port>(temper_globals::doubler.value), 3);
              *caseIndex = 3;
              core::awake_upon((*awaited), generator);
              return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
            case 1:
              *t = -1;
              *caseIndex = 2;
              break;
            case 2:
              core::Console::log(temper_globals::console.value, "twice " + std::to_string((*t)));
              *caseIndex = 6;
              break;
            case 3: {
              auto Result = core::get_promise_result_sync((*awaited));
              if (Result.has_value()) {
                *t = *Result;
              } else {
                *caseIndex = 1;
                continue;
              }
              *caseIndex = 2;
              break;
            }
            case 4:
              *t2 = -1;
              *caseIndex = 5;
              break;
            case 5:
              core::Console::log(temper_globals::console.value, "fails " + std::to_string((*t2)));
              *caseIndex = 10;
              break;
            case 6:
              *awaited2 = async_functions::askTwice(core::to_base<Port>(temper_globals::doubler.value), -3);
              *caseIndex = 7;
              core::awake_upon((*awaited2), generator);
              return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
            case 7: {
              auto Result2 = core::get_promise_result_sync((*awaited2));
              if (Result2.has_value()) {
                *t2 = *Result2;
              } else {
                *caseIndex = 4;
                continue;
              }
              *caseIndex = 5;
              break;
            }
            case 8:
              *t3 = TEMPER_STR("?");
              *caseIndex = 9;
              break;
            case 9:
              core::Console::log(temper_globals::console.value, (*t3));
              *caseIndex = 14;
              break;
            case 10:
              *awaited3 = async_functions::describe(core::to_base<Port>(temper_globals::doubler.value), 0);
              *caseIndex = 11;
              core::awake_upon((*awaited3), generator);
              return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
            case 11: {
              auto Result3 = core::get_promise_result_sync((*awaited3));
              if (Result3.has_value()) {
                *t3 = *Result3;
              } else {
                *caseIndex = 8;
                continue;
              }
              *caseIndex = 9;
              break;
            }
            case 12:
              *t4 = TEMPER_STR("?");
              *caseIndex = 13;
              break;
            case 13:
              core::Console::log(temper_globals::console.value, (*t4));
              *caseIndex = 18;
              break;
            case 14:
              *awaited4 = async_functions::describe(core::to_base<Port>(temper_globals::doubler.value), 1);
              *caseIndex = 15;
              core::awake_upon((*awaited4), generator);
              return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
            case 15: {
              auto Result4 = core::get_promise_result_sync((*awaited4));
              if (Result4.has_value()) {
                *t4 = *Result4;
              } else {
                *caseIndex = 12;
                continue;
              }
              *caseIndex = 13;
              break;
            }
            case 16:
              *t5 = TEMPER_STR("?");
              *caseIndex = 17;
              break;
            case 17:
              core::Console::log(temper_globals::console.value, (*t5));
              *caseIndex = 22;
              break;
            case 18:
              *awaited5 = async_functions::describe(core::to_base<Port>(temper_globals::doubler.value), -1);
              *caseIndex = 19;
              core::awake_upon((*awaited5), generator);
              return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
            case 19: {
              auto Result5 = core::get_promise_result_sync((*awaited5));
              if (Result5.has_value()) {
                *t5 = *Result5;
              } else {
                *caseIndex = 16;
                continue;
              }
              *caseIndex = 17;
              break;
            }
            case 20:
              *t6 = -1;
              *caseIndex = 21;
              break;
            case 21:
              core::Console::log(temper_globals::console.value, "asked " + std::to_string((*t6)));
              *caseIndex = 26;
              break;
            case 22:
              *awaited6 = async_functions::read(core::to_base<Source>(Asked::make(5)), core::to_base<Port>(temper_globals::doubler.value));
              *caseIndex = 23;
              core::awake_upon((*awaited6), generator);
              return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
            case 23: {
              auto Result6 = core::get_promise_result_sync((*awaited6));
              if (Result6.has_value()) {
                *t6 = *Result6;
              } else {
                *caseIndex = 20;
                continue;
              }
              *caseIndex = 21;
              break;
            }
            case 24:
              *t7 = -1;
              *caseIndex = 25;
              break;
            case 25:
              core::Console::log(temper_globals::console.value, "fixed " + std::to_string((*t7)));
              *caseIndex = 30;
              break;
            case 26:
              *awaited7 = async_functions::read(core::to_base<Source>(Fixed::make(5)), core::to_base<Port>(temper_globals::doubler.value));
              *caseIndex = 27;
              core::awake_upon((*awaited7), generator);
              return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
            case 27: {
              auto Result7 = core::get_promise_result_sync((*awaited7));
              if (Result7.has_value()) {
                *t7 = *Result7;
              } else {
                *caseIndex = 24;
                continue;
              }
              *caseIndex = 25;
              break;
            }
            case 28:
              *t8 = -1;
              *caseIndex = 29;
              break;
            case 29:
              core::Console::log(temper_globals::console.value, "total " + std::to_string((*t8)));
              *caseIndex = 34;
              break;
            case 30:
              *awaited8 = async_functions::total(core::to_base<Port>(temper_globals::doubler.value));
              *caseIndex = 31;
              core::awake_upon((*awaited8), generator);
              return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
            case 31: {
              auto Result8 = core::get_promise_result_sync((*awaited8));
              if (Result8.has_value()) {
                *t8 = *Result8;
              } else {
                *caseIndex = 28;
                continue;
              }
              *caseIndex = 29;
              break;
            }
            case 32:
              *t9 = TEMPER_STR("?");
              *caseIndex = 33;
              break;
            case 33:
              core::Console::log(temper_globals::console.value, (*t9));
              core::Console::log(temper_globals::console.value, "calls " + std::to_string(temper_globals::doubler.value->calls));
              *caseIndex = 38;
              break;
            case 34:
              *awaited9 = async_functions::later<core::Str>(TEMPER_STR("later"));
              *caseIndex = 35;
              core::awake_upon((*awaited9), generator);
              return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
            case 35: {
              auto Result9 = core::get_promise_result_sync((*awaited9));
              if (Result9.has_value()) {
                *t9 = *Result9;
              } else {
                *caseIndex = 32;
                continue;
              }
              *caseIndex = 33;
              break;
            }
            case 36:
              *t10 = TEMPER_STR("?");
              *caseIndex = 37;
              break;
            case 37:
              core::Console::log(temper_globals::console.value, (*t10));
              *caseIndex = 42;
              break;
            case 38:
              *awaited10 = async_functions::explain(temper_globals::doubler.value->ask(4));
              *caseIndex = 39;
              core::awake_upon((*awaited10), generator);
              return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
            case 39: {
              auto Result10 = core::get_promise_result_sync((*awaited10));
              if (Result10.has_value()) {
                *t10 = *Result10;
              } else {
                *caseIndex = 36;
                continue;
              }
              *caseIndex = 37;
              break;
            }
            case 40:
              *t11 = TEMPER_STR("?");
              *caseIndex = 41;
              break;
            case 41:
              core::Console::log(temper_globals::console.value, (*t11));
              *caseIndex = 46;
              break;
            case 42:
              *awaited11 = async_functions::explain(async_functions::deep(core::to_base<Port>(temper_globals::doubler.value)));
              *caseIndex = 43;
              core::awake_upon((*awaited11), generator);
              return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
            case 43: {
              auto Result11 = core::get_promise_result_sync((*awaited11));
              if (Result11.has_value()) {
                *t11 = *Result11;
              } else {
                *caseIndex = 40;
                continue;
              }
              *caseIndex = 41;
              break;
            }
            case 44:
              *t12 = TEMPER_STR("?");
              *caseIndex = 45;
              break;
            case 45:
              core::Console::log(temper_globals::console.value, (*t12));
              *caseIndex = 50;
              break;
            case 46:
              *awaited12 = async_functions::explain(halved(-5));
              *caseIndex = 47;
              core::awake_upon((*awaited12), generator);
              return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
            case 47: {
              auto Result12 = core::get_promise_result_sync((*awaited12));
              if (Result12.has_value()) {
                *t12 = *Result12;
              } else {
                *caseIndex = 44;
                continue;
              }
              *caseIndex = 45;
              break;
            }
            case 48:
              *t13 = TEMPER_STR("?");
              *caseIndex = 49;
              break;
            case 49:
              core::Console::log(temper_globals::console.value, (*t13));
              *caseIndex = 54;
              break;
            case 50:
              *awaited13 = async_functions::explain(broken());
              *caseIndex = 51;
              core::awake_upon((*awaited13), generator);
              return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
            case 51: {
              auto Result13 = core::get_promise_result_sync((*awaited13));
              if (Result13.has_value()) {
                *t13 = *Result13;
              } else {
                *caseIndex = 48;
                continue;
              }
              *caseIndex = 49;
              break;
            }
            case 52:
              *t14 = TEMPER_STR("?");
              *caseIndex = 53;
              break;
            case 53:
              core::Console::log(temper_globals::console.value, (*t14));
              *caseIndex = 58;
              break;
            case 54:
              *awaited14 = async_functions::explain(through());
              *caseIndex = 55;
              core::awake_upon((*awaited14), generator);
              return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
            case 55: {
              auto Result14 = core::get_promise_result_sync((*awaited14));
              if (Result14.has_value()) {
                *t14 = *Result14;
              } else {
                *caseIndex = 52;
                continue;
              }
              *caseIndex = 53;
              break;
            }
            case 56:
              *t15 = 0;
              *caseIndex = 57;
              break;
            case 57:
              core::Console::log(temper_globals::console.value, "found " + std::to_string((*t15)));
              *caseIndex = 62;
              break;
            case 58:
              *awaited15 = async_functions::found(core::to_base<Port>(temper_globals::doubler.value), 4);
              *caseIndex = 59;
              core::awake_upon((*awaited15), generator);
              return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
            case 59: {
              auto Result15 = core::get_promise_result_sync((*awaited15));
              if (Result15.has_value()) {
                *t15 = *Result15;
              } else {
                *caseIndex = 56;
                continue;
              }
              *caseIndex = 57;
              break;
            }
            case 60:
              *t16 = 0;
              *caseIndex = 61;
              break;
            case 61: {
              core::Console::log(temper_globals::console.value, "found " + std::to_string((*t16)));
              std::shared_ptr<std::vector<int32_t>> value2;
              auto sureResult = sure(2);
              if (sureResult.has_value()) {
                value2 = *sureResult;
              } else {
                value2 = core::List::make<int32_t>();
              }
              core::Str string = "sure " + std::to_string(core::List::length<int32_t>(value2)) + " ";
              std::shared_ptr<std::vector<int32_t>> value3;
              auto sureResult2 = sure(-2);
              if (sureResult2.has_value()) {
                value3 = *sureResult2;
              } else {
                value3 = core::List::make<int32_t>();
              }
              core::Console::log(temper_globals::console.value, string + std::to_string(core::List::length<int32_t>(value3)));
              return core::doneResult();
            }
            case 62:
              *awaited16 = async_functions::found(core::to_base<Port>(temper_globals::doubler.value), 5);
              *caseIndex = 63;
              core::awake_upon((*awaited16), generator);
              return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
            case 63: {
              auto Result16 = core::get_promise_result_sync((*awaited16));
              if (Result16.has_value()) {
                *t16 = *Result16;
              } else {
                *caseIndex = 60;
                continue;
              }
              *caseIndex = 61;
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
  });
}

}  // namespace async_functions
