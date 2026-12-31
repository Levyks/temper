// init.hpp
#pragma once

#include <temper-core/str.hpp>
#include <temper-core/failure.hpp>
#include <cstdint>
#include <memory>
#include <std/cancellation.hpp>

namespace cancellation {

// Runs the module's top level, once. Exported functions, constructors,
// static functions, and accessors run it first, so calling it is
// optional.
void global_init_init();

struct PortError;
struct PortLost;

struct PortError : public virtual temper::core::Failure {};

struct PortLost : public virtual PortError {
  int32_t port;
  static std::shared_ptr<PortLost> make(int32_t port);
  temper::core::Str get_message() const override;
  int32_t get_port() const;
};

}  // namespace cancellation

// init.cpp
#include <cancellation/init.hpp>

#include <temper-core/base_types.hpp>
#include <temper-core/module_init.hpp>
#include <temper-core/casting.hpp>
#include <temper-core/boolean.hpp>
#include <temper-core/console.hpp>
#include <temper-core/generator.hpp>
#include <temper-core/promise.hpp>
#include <temper-core/expected.hpp>
#include <string>

namespace cancellation {

namespace core = temper::core;

namespace temper_globals {

static core::GlobalSlot<std::shared_ptr<core::Console::Type>> console;
static core::GlobalSlot<std::shared_ptr<temper_std::CancelSource>> source;
static core::GlobalSlot<std::shared_ptr<temper_std::CancelToken>> token;
static core::GlobalSlot<std::shared_ptr<core::PromiseBuilder<int32_t>>> quick;
static core::GlobalSlot<std::shared_ptr<core::PromiseBuilder<int32_t>>> slow;
static core::GlobalSlot<std::shared_ptr<core::PromiseBuilder<int32_t>>> stuck;
static core::GlobalSlot<std::shared_ptr<temper_std::CancelSource>> other;

}  // namespace temper_globals

static core::Str checked(std::shared_ptr<temper_std::CancelToken> const & token) {
  auto checkResult = token->check();
  if (checkResult.has_value()) {
    return TEMPER_STR("goes on");
  } else {
    std::shared_ptr<temper_std::Cancelled> e = checkResult.error();
    return "stops: " + e->get_message();
  }
}

std::shared_ptr<PortLost> PortLost::make(int32_t port) {
  std::shared_ptr<PortLost> self = std::make_shared<PortLost>();
  self->port = port;
  return self;
}

core::Str PortLost::get_message() const {
  return "port lost (port: " + std::to_string(this->port) + ")";
}

int32_t PortLost::get_port() const {
  return this->port;
}

static std::shared_ptr<core::Promise<int32_t>> lost() {
  std::shared_ptr<core::PromiseBuilder<int32_t>> done = core::PromiseBuilderNs::make<int32_t>();
  auto fn = [=]() -> std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> {
    std::shared_ptr<int32_t> caseIndex = std::make_shared<int32_t>(0);
    auto convertedCoroutine = [=](std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>>) -> std::shared_ptr<core::GeneratorResult<std::shared_ptr<core::Empty>>> {
      int32_t caseIndexLocal = (*caseIndex);
      *caseIndex = -1;
      switch (caseIndexLocal) {
        case 0: {
          auto result = [&]() -> core::Expected<void, std::shared_ptr<PortLost>> {
            return core::unexpected(PortLost::make(3));
          }();
          if (!result.has_value()) {
            std::shared_ptr<PortLost> e = result.error();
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

static std::shared_ptr<core::Promise<core::Str>> why(std::shared_ptr<core::Promise<int32_t>> const & p) {
  std::shared_ptr<core::PromiseBuilder<core::Str>> done = core::PromiseBuilderNs::make<core::Str>();
  auto fn = [=]() -> std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> {
    std::shared_ptr<int32_t> caseIndex = std::make_shared<int32_t>(0);
    std::shared_ptr<core::Str> value = std::make_shared<core::Str>(core::Str());
    std::shared_ptr<std::shared_ptr<core::Failure>> cause = std::make_shared<std::shared_ptr<core::Failure>>(nullptr);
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
            *cause = (*e)->get_cause();
            *value = (*cause) != nullptr && dynamic_cast<temper_std::Cancelled const *>((*cause).get()) != nullptr ? TEMPER_STR("was cancelled") : (*cause) != nullptr && dynamic_cast<PortLost const *>((*cause).get()) != nullptr ? core::Str("lost port " + std::to_string(core::checked_cast<PortLost>((*cause))->port)) : TEMPER_STR("no reason");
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

void global_init_init() {
  core::init_once([] {
    temper_globals::console.construct();
    temper_globals::source.construct();
    temper_globals::token.construct();
    temper_globals::quick.construct();
    temper_globals::slow.construct();
    temper_globals::stuck.construct();
    temper_globals::other.construct();
    temper_std::global_init_cancellation();
    temper_globals::console.value = core::Console::get_console();
    temper_globals::source.value = temper_std::CancelSource::make();
    temper_globals::token.value = temper_globals::source.value->get_token();
    core::Console::log(temper_globals::console.value, "cancelled " + core::Boolean::toString(temper_globals::token.value->get_isCancelled()));
    temper_globals::token.value->onCancel([]() -> void { core::Console::log(temper_globals::console.value, TEMPER_STR("one")); });
    std::shared_ptr<temper_std::CancelRegistration> gone = temper_globals::token.value->onCancel([]() -> void { core::Console::log(temper_globals::console.value, TEMPER_STR("not shown")); });
    auto fn3 = []() -> void {
      core::Console::log(temper_globals::console.value, "three " + core::Boolean::toString(temper_globals::token.value->get_isCancelled()));
      temper_globals::token.value->onCancel([]() -> void { core::Console::log(temper_globals::console.value, TEMPER_STR("nested, at once")); });
    };
    temper_globals::token.value->onCancel(fn3);
    gone->remove();
    gone->remove();
    core::Console::log(temper_globals::console.value, cancellation::checked(temper_globals::token.value));
    temper_globals::quick.value = core::PromiseBuilderNs::make<int32_t>();
    temper_globals::slow.value = core::PromiseBuilderNs::make<int32_t>();
    temper_globals::stuck.value = core::PromiseBuilderNs::make<int32_t>();
    temper_globals::other.value = temper_std::CancelSource::make();
    auto fn4 = []() -> std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> {
      std::shared_ptr<int32_t> caseIndex = std::make_shared<int32_t>(0);
      std::shared_ptr<int32_t> t = std::make_shared<int32_t>(0);
      std::shared_ptr<std::shared_ptr<core::Promise<int32_t>>> awaited = std::make_shared<std::shared_ptr<core::Promise<int32_t>>>(nullptr);
      std::shared_ptr<int32_t> t2 = std::make_shared<int32_t>(0);
      std::shared_ptr<std::shared_ptr<core::Promise<int32_t>>> awaited2 = std::make_shared<std::shared_ptr<core::Promise<int32_t>>>(nullptr);
      std::shared_ptr<int32_t> t3 = std::make_shared<int32_t>(0);
      std::shared_ptr<std::shared_ptr<core::Promise<int32_t>>> awaited3 = std::make_shared<std::shared_ptr<core::Promise<int32_t>>>(nullptr);
      std::shared_ptr<core::Str> t4 = std::make_shared<core::Str>(core::Str());
      std::shared_ptr<std::shared_ptr<core::Promise<core::Str>>> awaited4 = std::make_shared<std::shared_ptr<core::Promise<core::Str>>>(nullptr);
      std::shared_ptr<core::Str> t5 = std::make_shared<core::Str>(core::Str());
      std::shared_ptr<std::shared_ptr<core::Promise<core::Str>>> awaited5 = std::make_shared<std::shared_ptr<core::Promise<core::Str>>>(nullptr);
      auto convertedCoroutine = [=](std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> generator) -> std::shared_ptr<core::GeneratorResult<std::shared_ptr<core::Empty>>> {
        while (true) {
          int32_t caseIndexLocal = (*caseIndex);
          *caseIndex = -1;
          switch (caseIndexLocal) {
            case 0: {
              std::shared_ptr<core::Promise<int32_t>> promise = core::getpromise(temper_globals::quick.value);
              *awaited = temper_std::cancellable<int32_t>(promise, temper_globals::other.value->get_token());
              *caseIndex = 3;
              core::awake_upon((*awaited), generator);
              return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
            }
            case 1:
              *t = -1;
              *caseIndex = 2;
              break;
            case 2:
              core::Console::log(temper_globals::console.value, "quick " + std::to_string((*t)));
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
              core::Console::log(temper_globals::console.value, "stuck " + std::to_string((*t2)));
              *caseIndex = 10;
              break;
            case 6:
              *awaited2 = temper_std::cancellable<int32_t>(core::getpromise(temper_globals::stuck.value), temper_globals::token.value);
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
              *t3 = -1;
              *caseIndex = 9;
              break;
            case 9:
              core::Console::log(temper_globals::console.value, "slow " + std::to_string((*t3)));
              *caseIndex = 14;
              break;
            case 10:
              *awaited3 = temper_std::cancellable<int32_t>(core::getpromise(temper_globals::slow.value), temper_globals::token.value);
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
              *awaited4 = cancellation::why(temper_std::cancellable<int32_t>(core::getpromise(temper_globals::slow.value), temper_globals::token.value));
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
              return core::doneResult();
            case 18: {
              std::shared_ptr<core::Promise<int32_t>> value2 = lost();
              *awaited5 = cancellation::why(temper_std::cancellable<int32_t>(value2, temper_globals::other.value->get_token()));
              *caseIndex = 19;
              core::awake_upon((*awaited5), generator);
              return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
            }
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
            default:
              return core::doneResult();
          }
        }
      };
      return core::safe_adapt_generator_fn<std::shared_ptr<core::Empty>>(convertedCoroutine);
    };
    core::async_run(fn4);
    auto fn5 = []() -> std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> {
      std::shared_ptr<int32_t> caseIndex = std::make_shared<int32_t>(0);
      std::shared_ptr<int32_t> got = std::make_shared<int32_t>(0);
      std::shared_ptr<std::shared_ptr<core::Promise<int32_t>>> awaited = std::make_shared<std::shared_ptr<core::Promise<int32_t>>>(nullptr);
      auto convertedCoroutine = [=](std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> generator) -> std::shared_ptr<core::GeneratorResult<std::shared_ptr<core::Empty>>> {
        while (true) {
          int32_t caseIndexLocal = (*caseIndex);
          *caseIndex = -1;
          switch (caseIndexLocal) {
            case 0:
              core::complete(temper_globals::quick.value, 1);
              *caseIndex = 3;
              break;
            case 1:
              *got = 0;
              *caseIndex = 2;
              break;
            case 2:
              core::Console::log(temper_globals::console.value, "got " + std::to_string((*got)));
              temper_globals::source.value->cancel();
              temper_globals::source.value->cancel();
              core::Console::log(temper_globals::console.value, cancellation::checked(temper_globals::token.value));
              temper_globals::token.value->onCancel([]() -> void { core::Console::log(temper_globals::console.value, TEMPER_STR("late, at once")); });
              core::complete(temper_globals::slow.value, 9);
              core::complete(temper_globals::stuck.value, 9);
              return core::doneResult();
            case 3:
              *awaited = core::getpromise(temper_globals::quick.value);
              *caseIndex = 4;
              core::awake_upon((*awaited), generator);
              return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
            case 4: {
              auto Result6 = core::get_promise_result_sync((*awaited));
              if (Result6.has_value()) {
                *got = *Result6;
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
    core::async_run(fn5);
  });
}

}  // namespace cancellation
