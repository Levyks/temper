// init.hpp
#pragma once

#include <temper-core/str.hpp>
#include <temper-core/failure.hpp>
#include <cstdint>
#include <memory>

namespace panic_causes_uncaught_panic_with_a_message {

// Runs the module's top level, once. Exported functions, constructors,
// static functions, and accessors run it first, so calling it is
// optional.
void global_init_init();

struct Problem;
struct NotPositive;

struct Problem : public virtual temper::core::Failure {};

struct NotPositive : public virtual Problem {
  int32_t n;
  static std::shared_ptr<NotPositive> make(int32_t n);
  temper::core::Str get_message() const override;
  int32_t get_n() const;
};

}  // namespace panic_causes_uncaught_panic_with_a_message

// init.cpp
#include <panic-causes-uncaught-panic-with-a-message/init.hpp>

#include <temper-core/base_types.hpp>
#include <temper-core/module_init.hpp>
#include <temper-core/console.hpp>
#include <temper-core/expected.hpp>
#include <string>

namespace panic_causes_uncaught_panic_with_a_message {

namespace core = temper::core;

std::shared_ptr<NotPositive> NotPositive::make(int32_t n) {
  std::shared_ptr<NotPositive> self = std::make_shared<NotPositive>();
  self->n = n;
  return self;
}

core::Str NotPositive::get_message() const {
  return "not positive (n: " + std::to_string(this->n) + ")";
}

int32_t NotPositive::get_n() const {
  return this->n;
}

static core::Expected<int32_t, std::shared_ptr<NotPositive>> positive(int32_t n) {
  if (n <= 0) {
    return core::unexpected(NotPositive::make(n));
  }
  return n;
}

static int32_t stop(core::Str const & why) {
  core::panic("stopped: " + why);
}

void global_init_init() {
  core::init_once([] {
    std::shared_ptr<core::Console::Type> console = core::Console::get_console();
    core::Console::log(console, TEMPER_STR("before"));
    int32_t value;
    auto positiveResult = positive(3);
    if (positiveResult.has_value()) {
      value = *positiveResult;
    } else {
      value = 0;
    }
    core::Console::log(console, "after " + std::to_string(panic_causes_uncaught_panic_with_a_message::stop(std::to_string(value) + " reasons")));
  });
}

}  // namespace panic_causes_uncaught_panic_with_a_message
