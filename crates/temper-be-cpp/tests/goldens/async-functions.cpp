// init.hpp
#pragma once

#include <temper-core/any_value.hpp>
#include <temper-core/nullable_param.hpp>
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
struct Gauge;
struct Source;
struct Fixed;
struct Asked;
struct Checker;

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

struct Gauge : public std::enable_shared_from_this<Gauge> {
  int32_t level;
  static std::shared_ptr<Gauge> make(int32_t level);
  std::shared_ptr<temper::core::Promise<int32_t>> fill(std::shared_ptr<Port> const & port, int32_t n);
  int32_t get_level();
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

struct Checker : public std::enable_shared_from_this<Checker> {
  std::shared_ptr<Port> port;
  temper::core::NullableParam<int32_t> limit;
  static std::shared_ptr<Checker> make(std::shared_ptr<Port> const & port);
  bool within(int32_t n) const;
  std::shared_ptr<temper::core::Promise<int32_t>> check(int32_t n) const;
  temper::core::NullableParam<int32_t> get_limit();
};

std::shared_ptr<temper::core::Promise<int32_t>> askTwice(std::shared_ptr<Port> const & port, int32_t n);

}  // namespace async_functions

// init.cpp
#include <async-functions/init.hpp>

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

std::shared_ptr<Gauge> Gauge::make(int32_t level) {
  global_init_init();
  std::shared_ptr<Gauge> self = std::make_shared<Gauge>();
  self->level = level;
  return self;
}

std::shared_ptr<core::Promise<int32_t>> Gauge::fill(std::shared_ptr<Port> const & port, int32_t n) {
  std::shared_ptr<Gauge> self = shared_from_this();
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
              *t = *Result;
              self->level = (*t);
              *value = self->level;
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

int32_t Gauge::get_level() {
  return this->level;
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

static core::Expected<int32_t, std::shared_ptr<Negative>> half(int32_t n) {
  if (n < 0) {
    return core::unexpected(Negative::make(n));
  }
  return n / 2;
}

static std::shared_ptr<core::Promise<core::Str>> sorted(std::shared_ptr<Source> const & source, std::shared_ptr<Port> const & port) {
  std::shared_ptr<core::PromiseBuilder<core::Str>> done = core::PromiseBuilderNs::make<core::Str>();
  auto fn = [=]() -> std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> {
    std::shared_ptr<int32_t> caseIndex = std::make_shared<int32_t>(0);
    std::shared_ptr<core::Str> value = std::make_shared<core::Str>(core::Str());
    std::shared_ptr<int32_t> first = std::make_shared<int32_t>(0);
    std::shared_ptr<int32_t> n = std::make_shared<int32_t>(0);
    std::shared_ptr<std::shared_ptr<core::Failure>> e = std::make_shared<std::shared_ptr<core::Failure>>(nullptr);
    std::shared_ptr<std::shared_ptr<core::Promise<int32_t>>> awaited = std::make_shared<std::shared_ptr<core::Promise<int32_t>>>(nullptr);
    auto convertedCoroutine = [=](std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> generator) -> std::shared_ptr<core::GeneratorResult<std::shared_ptr<core::Empty>>> {
      while (true) {
        int32_t caseIndexLocal = (*caseIndex);
        *caseIndex = -1;
        switch (caseIndexLocal) {
          case 0:
            *awaited = port->ask(1);
            *caseIndex = 2;
            core::awake_upon((*awaited), generator);
            return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
          case 1:
            core::breakwith(done, (*e));
            *caseIndex = -1;
            break;
          case 2: {
            std::shared_ptr<core::Failure> failure;
            {
              auto Result = core::get_promise_result_sync((*awaited));
              if (!Result.has_value()) {
                failure = Result.error();
                goto caught3;
              }
              *first = *Result;
              core::Str string;
              if (dynamic_cast<Fixed const *>(source.get()) != nullptr) {
                *n = core::checked_cast<Fixed>(source)->n;
                if ((*n) > (*first)) {
                  core::complete(done, TEMPER_STR("high"));
                  return core::doneResult();
                }
                string = "low " + std::to_string((*n));
              } else {
                core::Str string2;
                if (dynamic_cast<Asked const *>(source.get()) != nullptr) {
                  auto halfResult = half(core::checked_cast<Asked>(source)->n);
                  if (!halfResult.has_value()) {
                    failure = halfResult.error();
                    goto caught3;
                  }
                  string2 = "half " + std::to_string(*halfResult);
                } else {
                  string2 = core::panic<core::Str>();
                }
                string = string2;
              }
              *value = string;
              core::complete(done, (*value));
            }
            goto handled;
            caught3:;
            {
              *e = failure;
              *caseIndex = 1;
              continue;
            }
            handled:;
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

static core::Expected<int32_t, std::shared_ptr<AskError>> any(int32_t n) {
  if (n > 90) {
    return core::unexpected(Negative::make(n));
  }
  return n;
}

std::shared_ptr<Checker> Checker::make(std::shared_ptr<Port> const & port) {
  global_init_init();
  std::shared_ptr<Checker> self = std::make_shared<Checker>();
  self->port = port;
  self->limit = 50;
  return self;
}

bool Checker::within(int32_t n) const {
  if (n >= 0) {
    core::NullableParam<int32_t> subject = this->limit;
    return (subject == nullptr ? 0 : subject.value) != n;
  } else {
    return false;
  }
}

std::shared_ptr<core::Promise<int32_t>> Checker::check(int32_t n) const {
  std::shared_ptr<Checker const> self = shared_from_this();
  std::shared_ptr<core::PromiseBuilder<int32_t>> done = core::PromiseBuilderNs::make<int32_t>();
  auto fn = [=]() -> std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> {
    std::shared_ptr<int32_t> caseIndex = std::make_shared<int32_t>(0);
    std::shared_ptr<int32_t> value = std::make_shared<int32_t>(0);
    std::shared_ptr<int32_t> m = std::make_shared<int32_t>(0);
    std::shared_ptr<int32_t> got = std::make_shared<int32_t>(0);
    std::shared_ptr<std::shared_ptr<AskError>> e2 = std::make_shared<std::shared_ptr<AskError>>(nullptr);
    std::shared_ptr<std::shared_ptr<core::BrokenPromise>> e = std::make_shared<std::shared_ptr<core::BrokenPromise>>(nullptr);
    std::shared_ptr<std::shared_ptr<core::Promise<int32_t>>> awaited = std::make_shared<std::shared_ptr<core::Promise<int32_t>>>(nullptr);
    auto convertedCoroutine = [=](std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> generator) -> std::shared_ptr<core::GeneratorResult<std::shared_ptr<core::Empty>>> {
      while (true) {
        int32_t caseIndexLocal = (*caseIndex);
        *caseIndex = -1;
        switch (caseIndexLocal) {
          case 0: {
            auto result = [&]() -> core::Expected<void, std::shared_ptr<AskError>> {
              auto anyResult = any(n);
              if (!anyResult.has_value()) {
                return core::unexpected(anyResult.error());
              }
              *m = *anyResult;
              if (!self->within((*m))) {
                return core::unexpected(Negative::make(0));
              }
              return {};
            }();
            if (!result.has_value()) {
              std::shared_ptr<AskError> failure = result.error();
              *e2 = failure;
              *caseIndex = 1;
              continue;
            }
            *caseIndex = 4;
            break;
          }
          case 1:
            core::breakwith(done, core::to_base<core::Failure>((*e2)));
            *caseIndex = -1;
            break;
          case 2: {
            auto result2 = [&]() -> core::Expected<void, std::shared_ptr<Negative>> {
              return core::unexpected(core::with_cause(Negative::make(-1), (*e)));
            }();
            if (!result2.has_value()) {
              std::shared_ptr<Negative> failure = result2.error();
              *e2 = core::to_base<AskError>(failure);
              *caseIndex = 1;
              continue;
            }
            break;
          }
          case 3:
            *value = (*got);
            core::complete(done, (*value));
            *caseIndex = -1;
            break;
          case 4:
            *awaited = self->port->ask((*m));
            *caseIndex = 5;
            core::awake_upon((*awaited), generator);
            return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
          case 5: {
            auto Result = core::get_promise_result_sync((*awaited));
            if (Result.has_value()) {
              *got = *Result;
            } else {
              std::shared_ptr<core::BrokenPromise> failure = Result.error();
              *e = failure;
              *caseIndex = 2;
              continue;
            }
            *caseIndex = 3;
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

core::NullableParam<int32_t> Checker::get_limit() {
  return this->limit;
}

static std::shared_ptr<core::Promise<core::NullableParam<int32_t>>> noted(std::shared_ptr<Port> const & port, int32_t n) {
  std::shared_ptr<core::PromiseBuilder<core::NullableParam<int32_t>>> done = core::PromiseBuilderNs::make<core::NullableParam<int32_t>>();
  auto fn = [=]() -> std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> {
    std::shared_ptr<int32_t> caseIndex = std::make_shared<int32_t>(0);
    std::shared_ptr<core::NullableParam<int32_t>> value = std::make_shared<core::NullableParam<int32_t>>(nullptr);
    std::shared_ptr<core::NullableParam<int32_t>> got = std::make_shared<core::NullableParam<int32_t>>(nullptr);
    std::shared_ptr<std::shared_ptr<Negative>> e2 = std::make_shared<std::shared_ptr<Negative>>(nullptr);
    std::shared_ptr<std::shared_ptr<core::BrokenPromise>> e = std::make_shared<std::shared_ptr<core::BrokenPromise>>(nullptr);
    std::shared_ptr<std::shared_ptr<core::Promise<int32_t>>> awaited = std::make_shared<std::shared_ptr<core::Promise<int32_t>>>(nullptr);
    auto convertedCoroutine = [=](std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> generator) -> std::shared_ptr<core::GeneratorResult<std::shared_ptr<core::Empty>>> {
      while (true) {
        int32_t caseIndexLocal = (*caseIndex);
        *caseIndex = -1;
        switch (caseIndexLocal) {
          case 0:
            *awaited = port->ask(n);
            *caseIndex = 4;
            core::awake_upon((*awaited), generator);
            return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
          case 1:
            core::breakwith(done, core::to_base<core::Failure>((*e2)));
            *caseIndex = -1;
            break;
          case 2: {
            auto result = [&]() -> core::Expected<void, std::shared_ptr<Negative>> {
              core::Console::log(temper_globals::console.value, TEMPER_STR("noted"));
              return core::unexpected(core::with_cause(Negative::make(-2), (*e)));
            }();
            if (!result.has_value()) {
              std::shared_ptr<Negative> failure = result.error();
              *e2 = failure;
              *caseIndex = 1;
              continue;
            }
            break;
          }
          case 3:
            *value = (*got);
            core::complete(done, (*value));
            *caseIndex = -1;
            break;
          case 4: {
            auto Result = core::get_promise_result_sync((*awaited));
            if (Result.has_value()) {
              *got = *Result;
            } else {
              std::shared_ptr<core::BrokenPromise> failure = Result.error();
              *e = failure;
              *caseIndex = 2;
              continue;
            }
            *caseIndex = 3;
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

static int32_t firstOver(int32_t limit) {
  int32_t i = 1;
  while (true) {
    if (i > limit) {
      return i;
    }
    i = core::Int::mul(i, 2);
  }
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

static std::shared_ptr<core::Promise<core::Str>> tried(std::shared_ptr<Port> const & port, int32_t n) {
  std::shared_ptr<core::PromiseBuilder<core::Str>> done = core::PromiseBuilderNs::make<core::Str>();
  auto fn = [=]() -> std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> {
    std::shared_ptr<int32_t> caseIndex = std::make_shared<int32_t>(0);
    std::shared_ptr<core::Str> value = std::make_shared<core::Str>(core::Str());
    std::shared_ptr<int32_t> got = std::make_shared<int32_t>(0);
    std::shared_ptr<std::shared_ptr<core::BrokenPromise>> caught = std::make_shared<std::shared_ptr<core::BrokenPromise>>(nullptr);
    std::shared_ptr<core::NullableParam<int32_t>> held = std::make_shared<core::NullableParam<int32_t>>(nullptr);
    std::shared_ptr<std::shared_ptr<core::BrokenPromise>> e = std::make_shared<std::shared_ptr<core::BrokenPromise>>(nullptr);
    std::shared_ptr<int32_t> part = std::make_shared<int32_t>(0);
    std::shared_ptr<std::shared_ptr<Negative>> caught2 = std::make_shared<std::shared_ptr<Negative>>(nullptr);
    std::shared_ptr<core::NullableParam<int32_t>> held2 = std::make_shared<core::NullableParam<int32_t>>(nullptr);
    std::shared_ptr<std::shared_ptr<Negative>> e2 = std::make_shared<std::shared_ptr<Negative>>(nullptr);
    std::shared_ptr<int32_t> more = std::make_shared<int32_t>(0);
    std::shared_ptr<std::shared_ptr<Negative>> e4 = std::make_shared<std::shared_ptr<Negative>>(nullptr);
    std::shared_ptr<std::shared_ptr<core::BrokenPromise>> failure = std::make_shared<std::shared_ptr<core::BrokenPromise>>(nullptr);
    std::shared_ptr<std::shared_ptr<core::Promise<int32_t>>> awaited = std::make_shared<std::shared_ptr<core::Promise<int32_t>>>(nullptr);
    auto convertedCoroutine = [=](std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> generator) -> std::shared_ptr<core::GeneratorResult<std::shared_ptr<core::Empty>>> {
      while (true) {
        int32_t caseIndexLocal = (*caseIndex);
        *caseIndex = -1;
        switch (caseIndexLocal) {
          case 0:
            *caught = nullptr;
            *held = nullptr;
            *caseIndex = 4;
            break;
          case 1:
            core::breakwith(done, core::to_base<core::Failure>((*e4)));
            *caseIndex = -1;
            break;
          case 2:
            *caught = (*failure);
            *caseIndex = 3;
            break;
          case 3:
            if ((*held) == nullptr) {
              *caseIndex = 6;
            } else {
              *caseIndex = 8;
            }
            break;
          case 4:
            *awaited = port->ask(n);
            *caseIndex = 5;
            core::awake_upon((*awaited), generator);
            return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
          case 5: {
            auto Result = core::get_promise_result_sync((*awaited));
            if (Result.has_value()) {
              *held = *Result;
            } else {
              std::shared_ptr<core::BrokenPromise> failure2 = Result.error();
              *failure = failure2;
              *caseIndex = 2;
              continue;
            }
            *caseIndex = 3;
            break;
          }
          case 6:
            *e = (*caught);
            core::complete(done, core::Str("no: " + async_functions::why((*e))));
            return core::doneResult();
          case 7: {
            *caught2 = nullptr;
            *held2 = nullptr;
            auto halfResult = half(core::Int::sub((*got), 8));
            if (halfResult.has_value()) {
              *held2 = *halfResult;
            } else {
              std::shared_ptr<Negative> failure2 = halfResult.error();
              *caught2 = failure2;
            }
            if ((*held2) == nullptr) {
              *caseIndex = 9;
            } else {
              *caseIndex = 11;
            }
            break;
          }
          case 8:
            *got = (*held).value;
            *caseIndex = 7;
            break;
          case 9:
            *e2 = (*caught2);
            core::complete(done, core::Str("low " + std::to_string((*e2)->n)));
            return core::doneResult();
          case 10: {
            auto result = [&]() -> core::Expected<void, std::shared_ptr<Negative>> {
              auto halfResult2 = half((*part));
              if (halfResult2.has_value()) {
                *more = *halfResult2;
              } else {
                std::shared_ptr<Negative> e3 = halfResult2.error();
                core::Console::log(temper_globals::console.value, "less " + std::to_string(e3->n));
                return core::unexpected(e3);
              }
              if ((*more) > 9) {
                *caseIndex = 12;
              } else {
                *caseIndex = 13;
              }
              return {};
            }();
            if (!result.has_value()) {
              std::shared_ptr<Negative> failure2 = result.error();
              *e4 = failure2;
              *caseIndex = 1;
              continue;
            }
            break;
          }
          case 11:
            *part = (*held2).value;
            *caseIndex = 10;
            break;
          case 12:
            core::complete(done, TEMPER_STR("more"));
            return core::doneResult();
          case 13:
            *value = "gave " + std::to_string((*part));
            core::complete(done, (*value));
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
      std::shared_ptr<std::shared_ptr<Checker>> checker = std::make_shared<std::shared_ptr<Checker>>(nullptr);
      std::shared_ptr<core::NullableParam<int32_t>> kept = std::make_shared<core::NullableParam<int32_t>>(nullptr);
      std::shared_ptr<core::NullableParam<int32_t>> lost = std::make_shared<core::NullableParam<int32_t>>(nullptr);
      std::shared_ptr<std::shared_ptr<Gauge>> gauge = std::make_shared<std::shared_ptr<Gauge>>(nullptr);
      std::shared_ptr<int32_t> filled = std::make_shared<int32_t>(0);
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
      std::shared_ptr<core::Str> t17 = std::make_shared<core::Str>(core::Str());
      std::shared_ptr<std::shared_ptr<core::Promise<core::Str>>> awaited17 = std::make_shared<std::shared_ptr<core::Promise<core::Str>>>(nullptr);
      std::shared_ptr<core::Str> t18 = std::make_shared<core::Str>(core::Str());
      std::shared_ptr<std::shared_ptr<core::Promise<core::Str>>> awaited18 = std::make_shared<std::shared_ptr<core::Promise<core::Str>>>(nullptr);
      std::shared_ptr<core::Str> t19 = std::make_shared<core::Str>(core::Str());
      std::shared_ptr<std::shared_ptr<core::Promise<core::Str>>> awaited19 = std::make_shared<std::shared_ptr<core::Promise<core::Str>>>(nullptr);
      std::shared_ptr<core::Str> t20 = std::make_shared<core::Str>(core::Str());
      std::shared_ptr<std::shared_ptr<core::Promise<core::Str>>> awaited20 = std::make_shared<std::shared_ptr<core::Promise<core::Str>>>(nullptr);
      std::shared_ptr<core::Str> t21 = std::make_shared<core::Str>(core::Str());
      std::shared_ptr<std::shared_ptr<core::Promise<core::Str>>> awaited21 = std::make_shared<std::shared_ptr<core::Promise<core::Str>>>(nullptr);
      std::shared_ptr<core::Str> t22 = std::make_shared<core::Str>(core::Str());
      std::shared_ptr<std::shared_ptr<core::Promise<core::Str>>> awaited22 = std::make_shared<std::shared_ptr<core::Promise<core::Str>>>(nullptr);
      std::shared_ptr<core::Str> t23 = std::make_shared<core::Str>(core::Str());
      std::shared_ptr<std::shared_ptr<core::Promise<core::Str>>> awaited23 = std::make_shared<std::shared_ptr<core::Promise<core::Str>>>(nullptr);
      std::shared_ptr<core::Str> t24 = std::make_shared<core::Str>(core::Str());
      std::shared_ptr<std::shared_ptr<core::Promise<core::Str>>> awaited24 = std::make_shared<std::shared_ptr<core::Promise<core::Str>>>(nullptr);
      std::shared_ptr<core::Str> t25 = std::make_shared<core::Str>(core::Str());
      std::shared_ptr<std::shared_ptr<core::Promise<core::Str>>> awaited25 = std::make_shared<std::shared_ptr<core::Promise<core::Str>>>(nullptr);
      std::shared_ptr<core::Str> t26 = std::make_shared<core::Str>(core::Str());
      std::shared_ptr<std::shared_ptr<core::Promise<core::Str>>> awaited26 = std::make_shared<std::shared_ptr<core::Promise<core::Str>>>(nullptr);
      std::shared_ptr<std::shared_ptr<core::Promise<core::NullableParam<int32_t>>>> awaited27 = std::make_shared<std::shared_ptr<core::Promise<core::NullableParam<int32_t>>>>(nullptr);
      std::shared_ptr<std::shared_ptr<core::Promise<core::NullableParam<int32_t>>>> awaited28 = std::make_shared<std::shared_ptr<core::Promise<core::NullableParam<int32_t>>>>(nullptr);
      std::shared_ptr<std::shared_ptr<core::Promise<int32_t>>> awaited29 = std::make_shared<std::shared_ptr<core::Promise<int32_t>>>(nullptr);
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
            case 61:
              core::Console::log(temper_globals::console.value, "found " + std::to_string((*t16)));
              *caseIndex = 66;
              break;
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
            case 64:
              *t17 = TEMPER_STR("?");
              *caseIndex = 65;
              break;
            case 65:
              core::Console::log(temper_globals::console.value, (*t17));
              *caseIndex = 70;
              break;
            case 66:
              *awaited17 = async_functions::sorted(core::to_base<Source>(Fixed::make(9)), core::to_base<Port>(temper_globals::doubler.value));
              *caseIndex = 67;
              core::awake_upon((*awaited17), generator);
              return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
            case 67: {
              auto Result17 = core::get_promise_result_sync((*awaited17));
              if (Result17.has_value()) {
                *t17 = *Result17;
              } else {
                *caseIndex = 64;
                continue;
              }
              *caseIndex = 65;
              break;
            }
            case 68:
              *t18 = TEMPER_STR("?");
              *caseIndex = 69;
              break;
            case 69:
              core::Console::log(temper_globals::console.value, (*t18));
              *caseIndex = 74;
              break;
            case 70:
              *awaited18 = async_functions::sorted(core::to_base<Source>(Fixed::make(1)), core::to_base<Port>(temper_globals::doubler.value));
              *caseIndex = 71;
              core::awake_upon((*awaited18), generator);
              return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
            case 71: {
              auto Result18 = core::get_promise_result_sync((*awaited18));
              if (Result18.has_value()) {
                *t18 = *Result18;
              } else {
                *caseIndex = 68;
                continue;
              }
              *caseIndex = 69;
              break;
            }
            case 72:
              *t19 = TEMPER_STR("?");
              *caseIndex = 73;
              break;
            case 73:
              core::Console::log(temper_globals::console.value, (*t19));
              *caseIndex = 78;
              break;
            case 74:
              *awaited19 = async_functions::sorted(core::to_base<Source>(Asked::make(3)), core::to_base<Port>(temper_globals::doubler.value));
              *caseIndex = 75;
              core::awake_upon((*awaited19), generator);
              return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
            case 75: {
              auto Result19 = core::get_promise_result_sync((*awaited19));
              if (Result19.has_value()) {
                *t19 = *Result19;
              } else {
                *caseIndex = 72;
                continue;
              }
              *caseIndex = 73;
              break;
            }
            case 76:
              *t20 = TEMPER_STR("?");
              *caseIndex = 77;
              break;
            case 77:
              core::Console::log(temper_globals::console.value, (*t20));
              *checker = Checker::make(core::to_base<Port>(temper_globals::doubler.value));
              *caseIndex = 82;
              break;
            case 78:
              *awaited20 = async_functions::sorted(core::to_base<Source>(Asked::make(-3)), core::to_base<Port>(temper_globals::doubler.value));
              *caseIndex = 79;
              core::awake_upon((*awaited20), generator);
              return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
            case 79: {
              auto Result20 = core::get_promise_result_sync((*awaited20));
              if (Result20.has_value()) {
                *t20 = *Result20;
              } else {
                *caseIndex = 76;
                continue;
              }
              *caseIndex = 77;
              break;
            }
            case 80:
              *t21 = TEMPER_STR("?");
              *caseIndex = 81;
              break;
            case 81:
              core::Console::log(temper_globals::console.value, (*t21));
              *caseIndex = 86;
              break;
            case 82:
              *awaited21 = async_functions::explain((*checker)->check(4));
              *caseIndex = 83;
              core::awake_upon((*awaited21), generator);
              return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
            case 83: {
              auto Result21 = core::get_promise_result_sync((*awaited21));
              if (Result21.has_value()) {
                *t21 = *Result21;
              } else {
                *caseIndex = 80;
                continue;
              }
              *caseIndex = 81;
              break;
            }
            case 84:
              *t22 = TEMPER_STR("?");
              *caseIndex = 85;
              break;
            case 85:
              core::Console::log(temper_globals::console.value, (*t22));
              *caseIndex = 90;
              break;
            case 86:
              *awaited22 = async_functions::explain((*checker)->check(50));
              *caseIndex = 87;
              core::awake_upon((*awaited22), generator);
              return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
            case 87: {
              auto Result22 = core::get_promise_result_sync((*awaited22));
              if (Result22.has_value()) {
                *t22 = *Result22;
              } else {
                *caseIndex = 84;
                continue;
              }
              *caseIndex = 85;
              break;
            }
            case 88:
              *t23 = TEMPER_STR("?");
              *caseIndex = 89;
              break;
            case 89:
              core::Console::log(temper_globals::console.value, (*t23));
              *caseIndex = 94;
              break;
            case 90:
              *awaited23 = async_functions::explain((*checker)->check(99));
              *caseIndex = 91;
              core::awake_upon((*awaited23), generator);
              return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
            case 91: {
              auto Result23 = core::get_promise_result_sync((*awaited23));
              if (Result23.has_value()) {
                *t23 = *Result23;
              } else {
                *caseIndex = 88;
                continue;
              }
              *caseIndex = 89;
              break;
            }
            case 92:
              *t24 = TEMPER_STR("?");
              *caseIndex = 93;
              break;
            case 93:
              core::Console::log(temper_globals::console.value, (*t24));
              *caseIndex = 98;
              break;
            case 94:
              *awaited24 = async_functions::tried(core::to_base<Port>(temper_globals::doubler.value), 5);
              *caseIndex = 95;
              core::awake_upon((*awaited24), generator);
              return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
            case 95: {
              auto Result24 = core::get_promise_result_sync((*awaited24));
              if (Result24.has_value()) {
                *t24 = *Result24;
              } else {
                *caseIndex = 92;
                continue;
              }
              *caseIndex = 93;
              break;
            }
            case 96:
              *t25 = TEMPER_STR("?");
              *caseIndex = 97;
              break;
            case 97:
              core::Console::log(temper_globals::console.value, (*t25));
              *caseIndex = 102;
              break;
            case 98:
              *awaited25 = async_functions::tried(core::to_base<Port>(temper_globals::doubler.value), 1);
              *caseIndex = 99;
              core::awake_upon((*awaited25), generator);
              return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
            case 99: {
              auto Result25 = core::get_promise_result_sync((*awaited25));
              if (Result25.has_value()) {
                *t25 = *Result25;
              } else {
                *caseIndex = 96;
                continue;
              }
              *caseIndex = 97;
              break;
            }
            case 100:
              *t26 = TEMPER_STR("?");
              *caseIndex = 101;
              break;
            case 101:
              core::Console::log(temper_globals::console.value, (*t26));
              *caseIndex = 106;
              break;
            case 102:
              *awaited26 = async_functions::tried(core::to_base<Port>(temper_globals::doubler.value), -1);
              *caseIndex = 103;
              core::awake_upon((*awaited26), generator);
              return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
            case 103: {
              auto Result26 = core::get_promise_result_sync((*awaited26));
              if (Result26.has_value()) {
                *t26 = *Result26;
              } else {
                *caseIndex = 100;
                continue;
              }
              *caseIndex = 101;
              break;
            }
            case 104:
              *kept = nullptr;
              *caseIndex = 105;
              break;
            case 105:
              *awaited28 = async_functions::noted(core::to_base<Port>(temper_globals::doubler.value), -3);
              *caseIndex = 110;
              core::awake_upon((*awaited28), generator);
              return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
            case 106:
              *awaited27 = async_functions::noted(core::to_base<Port>(temper_globals::doubler.value), 3);
              *caseIndex = 107;
              core::awake_upon((*awaited27), generator);
              return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
            case 107: {
              auto Result27 = core::get_promise_result_sync((*awaited27));
              if (Result27.has_value()) {
                *kept = *Result27;
              } else {
                *caseIndex = 104;
                continue;
              }
              *caseIndex = 105;
              break;
            }
            case 108:
              *lost = nullptr;
              *caseIndex = 109;
              break;
            case 109: {
              core::Console::log(temper_globals::console.value, std::to_string((*kept) == nullptr ? 0 : (*kept).value) + " " + std::to_string((*lost) == nullptr ? 0 : (*lost).value));
              core::Console::log(temper_globals::console.value, "over " + std::to_string(firstOver(20)));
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
              *gauge = Gauge::make(0);
              *caseIndex = 113;
              break;
            }
            case 110: {
              auto Result28 = core::get_promise_result_sync((*awaited28));
              if (Result28.has_value()) {
                *lost = *Result28;
              } else {
                *caseIndex = 108;
                continue;
              }
              *caseIndex = 109;
              break;
            }
            case 111:
              *filled = 0;
              *caseIndex = 112;
              break;
            case 112:
              core::Console::log(temper_globals::console.value, "gauge " + std::to_string((*gauge)->level) + " " + std::to_string((*filled)));
              return core::doneResult();
            case 113:
              *awaited29 = (*gauge)->fill(core::to_base<Port>(temper_globals::doubler.value), 6);
              *caseIndex = 114;
              core::awake_upon((*awaited29), generator);
              return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
            case 114: {
              auto Result29 = core::get_promise_result_sync((*awaited29));
              if (Result29.has_value()) {
                *filled = *Result29;
              } else {
                *caseIndex = 111;
                continue;
              }
              *caseIndex = 112;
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
