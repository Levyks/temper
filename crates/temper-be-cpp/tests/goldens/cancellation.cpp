// init.hpp
#pragma once

#include <std/cancellation.hpp>

namespace cancellation {

// Runs the module's top level, once. Exported functions, constructors,
// static functions, and accessors run it first, so calling it is
// optional.
void global_init_init();

}  // namespace cancellation

// init.cpp
#include <cancellation/init.hpp>

#include <temper-core/temper_bubble.hpp>
#include <temper-core/str.hpp>
#include <temper-core/base_types.hpp>
#include <temper-core/module_init.hpp>
#include <temper-core/boolean.hpp>
#include <temper-core/console.hpp>
#include <temper-core/generator.hpp>
#include <temper-core/promise.hpp>
#include <cstdint>
#include <memory>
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
  try {
    token->check();
    return TEMPER_STR("goes on");
  } catch (core::TemperBubble const &) {
    return TEMPER_STR("stops");
  }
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
      auto convertedCoroutine = [=](std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> generator) -> std::shared_ptr<core::GeneratorResult<std::shared_ptr<core::Empty>>> {
        while (true) {
          int32_t caseIndexLocal = (*caseIndex);
          *caseIndex = -1;
          switch (caseIndexLocal) {
            case 0:
              try {
                std::shared_ptr<core::Promise<int32_t>> promise = core::getpromise(temper_globals::quick.value);
                *awaited = temper_std::cancellable<int32_t>(promise, temper_globals::other.value->get_token());
                *caseIndex = 3;
                core::awake_upon((*awaited), generator);
                return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
              } catch (core::TemperBubble const &) {
                *caseIndex = 1;
              }
              break;
            case 1:
              *t = -1;
              *caseIndex = 2;
              break;
            case 2:
              core::Console::log(temper_globals::console.value, "quick " + std::to_string((*t)));
              *caseIndex = 6;
              break;
            case 3:
              try {
                *t = core::get_promise_result_sync((*awaited));
                *caseIndex = 2;
              } catch (core::TemperBubble const &) {
                *caseIndex = 1;
              }
              break;
            case 4:
              *t2 = -1;
              *caseIndex = 5;
              break;
            case 5:
              core::Console::log(temper_globals::console.value, "stuck " + std::to_string((*t2)));
              *caseIndex = 10;
              break;
            case 6:
              try {
                *awaited2 = temper_std::cancellable<int32_t>(core::getpromise(temper_globals::stuck.value), temper_globals::token.value);
                *caseIndex = 7;
                core::awake_upon((*awaited2), generator);
                return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
              } catch (core::TemperBubble const &) {
                *caseIndex = 4;
              }
              break;
            case 7:
              try {
                *t2 = core::get_promise_result_sync((*awaited2));
                *caseIndex = 5;
              } catch (core::TemperBubble const &) {
                *caseIndex = 4;
              }
              break;
            case 8:
              *t3 = -1;
              *caseIndex = 9;
              break;
            case 9:
              core::Console::log(temper_globals::console.value, "slow " + std::to_string((*t3)));
              return core::doneResult();
            case 10:
              try {
                *awaited3 = temper_std::cancellable<int32_t>(core::getpromise(temper_globals::slow.value), temper_globals::token.value);
                *caseIndex = 11;
                core::awake_upon((*awaited3), generator);
                return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
              } catch (core::TemperBubble const &) {
                *caseIndex = 8;
              }
              break;
            case 11:
              try {
                *t3 = core::get_promise_result_sync((*awaited3));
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
              try {
                *awaited = core::getpromise(temper_globals::quick.value);
                *caseIndex = 4;
                core::awake_upon((*awaited), generator);
                return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
              } catch (core::TemperBubble const &) {
                *caseIndex = 1;
              }
              break;
            case 4:
              try {
                *got = core::get_promise_result_sync((*awaited));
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
    core::async_run(fn5);
  });
}

}  // namespace cancellation
