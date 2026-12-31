// init.hpp
#pragma once

#include <temper-core/any_value.hpp>
#include <temper-core/promise.hpp>
#include <cstdint>
#include <memory>

namespace async_functions {

// Runs the module's top level, once. Exported functions, constructors,
// static functions, and accessors run it first, so calling it is
// optional.
void global_init_init();

struct Port;
struct Doubler;
struct Source;
struct Fixed;
struct Asked;

struct Port : public virtual temper::core::AnyValueBase {
  virtual std::shared_ptr<temper::core::Promise<int32_t>> ask(int32_t n) = 0;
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

#include <temper-core/temper_bubble.hpp>
#include <temper-core/nullable_param.hpp>
#include <temper-core/str.hpp>
#include <temper-core/base_types.hpp>
#include <temper-core/module_init.hpp>
#include <temper-core/casting.hpp>
#include <temper-core/int.hpp>
#include <temper-core/console.hpp>
#include <temper-core/generator.hpp>
#include <string>

namespace async_functions {

namespace core = temper::core;

namespace temper_globals {

static core::GlobalSlot<std::shared_ptr<core::Console::Type>> console;
static core::GlobalSlot<std::shared_ptr<Doubler>> doubler;

}  // namespace temper_globals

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
        case 0:
          try {
            self->calls = core::Int::add(self->calls, 1);
            if (n < 0) {
              core::bubble();
            }
            *value = core::Int::mul(n, 2);
            core::complete(done, (*value));
          } catch (core::TemperBubble const &) {
            core::breakpromise(done);
          }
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
    std::shared_ptr<std::shared_ptr<core::Promise<int32_t>>> awaited = std::make_shared<std::shared_ptr<core::Promise<int32_t>>>(nullptr);
    std::shared_ptr<std::shared_ptr<core::Promise<int32_t>>> awaited2 = std::make_shared<std::shared_ptr<core::Promise<int32_t>>>(nullptr);
    auto convertedCoroutine = [=](std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> generator) -> std::shared_ptr<core::GeneratorResult<std::shared_ptr<core::Empty>>> {
      while (true) {
        int32_t caseIndexLocal = (*caseIndex);
        *caseIndex = -1;
        switch (caseIndexLocal) {
          case 0:
            try {
              *awaited = port->ask(n);
              *caseIndex = 2;
              core::awake_upon((*awaited), generator);
              return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
            } catch (core::TemperBubble const &) {
              *caseIndex = 1;
            }
            break;
          case 1:
            core::breakpromise(done);
            *caseIndex = -1;
            break;
          case 2:
            try {
              *first = core::get_promise_result_sync((*awaited));
              *awaited2 = port->ask((*first));
              *caseIndex = 3;
              core::awake_upon((*awaited2), generator);
              return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
            } catch (core::TemperBubble const &) {
              *caseIndex = 1;
            }
            break;
          case 3:
            try {
              *value = core::get_promise_result_sync((*awaited2));
              core::complete(done, (*value));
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
            try {
              if (n == 0) {
                core::complete(done, TEMPER_STR("zero"));
                return core::doneResult();
              }
              *caseIndex = 4;
            } catch (core::TemperBubble const &) {
              *caseIndex = 1;
            }
            break;
          case 1:
            core::breakpromise(done);
            *caseIndex = -1;
            break;
          case 2:
            try {
              *r = -1;
              *caseIndex = 3;
            } catch (core::TemperBubble const &) {
              *caseIndex = 1;
            }
            break;
          case 3:
            try {
              if ((*r) < 0) {
                core::complete(done, TEMPER_STR("failed"));
                return core::doneResult();
              } else {
                core::complete(done, core::Str("got " + std::to_string((*r))));
                return core::doneResult();
              }
            } catch (core::TemperBubble const &) {
              *caseIndex = 1;
            }
            break;
          case 4:
            try {
              *awaited = port->ask(n);
              *caseIndex = 5;
              core::awake_upon((*awaited), generator);
              return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
            } catch (core::TemperBubble const &) {
              *caseIndex = 2;
            }
            break;
          case 5:
            try {
              *r = core::get_promise_result_sync((*awaited));
              *caseIndex = 3;
            } catch (core::TemperBubble const &) {
              *caseIndex = 2;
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
    std::shared_ptr<int32_t> t = std::make_shared<int32_t>(0);
    std::shared_ptr<std::shared_ptr<core::Promise<int32_t>>> awaited = std::make_shared<std::shared_ptr<core::Promise<int32_t>>>(nullptr);
    auto convertedCoroutine = [=](std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> generator) -> std::shared_ptr<core::GeneratorResult<std::shared_ptr<core::Empty>>> {
      while (true) {
        int32_t caseIndexLocal = (*caseIndex);
        *caseIndex = -1;
        switch (caseIndexLocal) {
          case 0:
            try {
              if (dynamic_cast<Asked const *>(source.get()) != nullptr) {
                *caseIndex = 2;
              } else {
                *caseIndex = 4;
              }
            } catch (core::TemperBubble const &) {
              *caseIndex = 1;
            }
            break;
          case 1:
            core::breakpromise(done);
            *caseIndex = -1;
            break;
          case 2:
            try {
              *awaited = port->ask(core::checked_cast<Asked>(source)->n);
              *caseIndex = 5;
              core::awake_upon((*awaited), generator);
              return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
            } catch (core::TemperBubble const &) {
              *caseIndex = 1;
            }
            break;
          case 3:
            try {
              core::complete(done, (*value));
              *caseIndex = -1;
            } catch (core::TemperBubble const &) {
              *caseIndex = 1;
            }
            break;
          case 4:
            try {
              *value = dynamic_cast<Fixed const *>(source.get()) != nullptr ? core::checked_cast<Fixed>(source)->n : core::panic<int32_t>();
              *caseIndex = 3;
            } catch (core::TemperBubble const &) {
              *caseIndex = 1;
            }
            break;
          case 5:
            try {
              *t = core::get_promise_result_sync((*awaited));
              core::complete(done, (*t));
              return core::doneResult();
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
            core::breakpromise(done);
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
              if ((*i) == 2) {
                *i = core::Int::add((*i), 1);
                *caseIndex = 2;
                continue;
              }
              *awaited = port->ask((*i));
              *caseIndex = 5;
              core::awake_upon((*awaited), generator);
              return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
            } catch (core::TemperBubble const &) {
              *caseIndex = 1;
            }
            break;
          case 4:
            try {
              *value = (*sum);
              core::complete(done, (*value));
              *caseIndex = -1;
            } catch (core::TemperBubble const &) {
              *caseIndex = 1;
            }
            break;
          case 5:
            try {
              *one = core::get_promise_result_sync((*awaited));
              *sum = core::Int::add((*sum), (*one));
              *i = core::Int::add((*i), 1);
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
      auto convertedCoroutine = [=](std::shared_ptr<core::SafeGenerator<std::shared_ptr<core::Empty>>> generator) -> std::shared_ptr<core::GeneratorResult<std::shared_ptr<core::Empty>>> {
        while (true) {
          int32_t caseIndexLocal = (*caseIndex);
          *caseIndex = -1;
          switch (caseIndexLocal) {
            case 0:
              try {
                *awaited = async_functions::askTwice(core::to_base<Port>(temper_globals::doubler.value), 3);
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
              core::Console::log(temper_globals::console.value, "twice " + std::to_string((*t)));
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
              core::Console::log(temper_globals::console.value, "fails " + std::to_string((*t2)));
              *caseIndex = 10;
              break;
            case 6:
              try {
                *awaited2 = async_functions::askTwice(core::to_base<Port>(temper_globals::doubler.value), -3);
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
              *t3 = TEMPER_STR("?");
              *caseIndex = 9;
              break;
            case 9:
              core::Console::log(temper_globals::console.value, (*t3));
              *caseIndex = 14;
              break;
            case 10:
              try {
                *awaited3 = async_functions::describe(core::to_base<Port>(temper_globals::doubler.value), 0);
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
            case 12:
              *t4 = TEMPER_STR("?");
              *caseIndex = 13;
              break;
            case 13:
              core::Console::log(temper_globals::console.value, (*t4));
              *caseIndex = 18;
              break;
            case 14:
              try {
                *awaited4 = async_functions::describe(core::to_base<Port>(temper_globals::doubler.value), 1);
                *caseIndex = 15;
                core::awake_upon((*awaited4), generator);
                return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
              } catch (core::TemperBubble const &) {
                *caseIndex = 12;
              }
              break;
            case 15:
              try {
                *t4 = core::get_promise_result_sync((*awaited4));
                *caseIndex = 13;
              } catch (core::TemperBubble const &) {
                *caseIndex = 12;
              }
              break;
            case 16:
              *t5 = TEMPER_STR("?");
              *caseIndex = 17;
              break;
            case 17:
              core::Console::log(temper_globals::console.value, (*t5));
              *caseIndex = 22;
              break;
            case 18:
              try {
                *awaited5 = async_functions::describe(core::to_base<Port>(temper_globals::doubler.value), -1);
                *caseIndex = 19;
                core::awake_upon((*awaited5), generator);
                return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
              } catch (core::TemperBubble const &) {
                *caseIndex = 16;
              }
              break;
            case 19:
              try {
                *t5 = core::get_promise_result_sync((*awaited5));
                *caseIndex = 17;
              } catch (core::TemperBubble const &) {
                *caseIndex = 16;
              }
              break;
            case 20:
              *t6 = -1;
              *caseIndex = 21;
              break;
            case 21:
              core::Console::log(temper_globals::console.value, "asked " + std::to_string((*t6)));
              *caseIndex = 26;
              break;
            case 22:
              try {
                *awaited6 = async_functions::read(core::to_base<Source>(Asked::make(5)), core::to_base<Port>(temper_globals::doubler.value));
                *caseIndex = 23;
                core::awake_upon((*awaited6), generator);
                return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
              } catch (core::TemperBubble const &) {
                *caseIndex = 20;
              }
              break;
            case 23:
              try {
                *t6 = core::get_promise_result_sync((*awaited6));
                *caseIndex = 21;
              } catch (core::TemperBubble const &) {
                *caseIndex = 20;
              }
              break;
            case 24:
              *t7 = -1;
              *caseIndex = 25;
              break;
            case 25:
              core::Console::log(temper_globals::console.value, "fixed " + std::to_string((*t7)));
              *caseIndex = 30;
              break;
            case 26:
              try {
                *awaited7 = async_functions::read(core::to_base<Source>(Fixed::make(5)), core::to_base<Port>(temper_globals::doubler.value));
                *caseIndex = 27;
                core::awake_upon((*awaited7), generator);
                return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
              } catch (core::TemperBubble const &) {
                *caseIndex = 24;
              }
              break;
            case 27:
              try {
                *t7 = core::get_promise_result_sync((*awaited7));
                *caseIndex = 25;
              } catch (core::TemperBubble const &) {
                *caseIndex = 24;
              }
              break;
            case 28:
              *t8 = -1;
              *caseIndex = 29;
              break;
            case 29:
              core::Console::log(temper_globals::console.value, "total " + std::to_string((*t8)));
              *caseIndex = 34;
              break;
            case 30:
              try {
                *awaited8 = async_functions::total(core::to_base<Port>(temper_globals::doubler.value));
                *caseIndex = 31;
                core::awake_upon((*awaited8), generator);
                return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
              } catch (core::TemperBubble const &) {
                *caseIndex = 28;
              }
              break;
            case 31:
              try {
                *t8 = core::get_promise_result_sync((*awaited8));
                *caseIndex = 29;
              } catch (core::TemperBubble const &) {
                *caseIndex = 28;
              }
              break;
            case 32:
              *t9 = TEMPER_STR("?");
              *caseIndex = 33;
              break;
            case 33:
              core::Console::log(temper_globals::console.value, (*t9));
              core::Console::log(temper_globals::console.value, "calls " + std::to_string(temper_globals::doubler.value->calls));
              return core::doneResult();
            case 34:
              try {
                *awaited9 = async_functions::later<core::Str>(TEMPER_STR("later"));
                *caseIndex = 35;
                core::awake_upon((*awaited9), generator);
                return core::ValueResult<std::shared_ptr<core::Empty>>::make(core::empty());
              } catch (core::TemperBubble const &) {
                *caseIndex = 32;
              }
              break;
            case 35:
              try {
                *t9 = core::get_promise_result_sync((*awaited9));
                *caseIndex = 33;
              } catch (core::TemperBubble const &) {
                *caseIndex = 32;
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
  });
}

}  // namespace async_functions
