// link.hpp
#pragma once

#include <temper-core/str.hpp>
#include <temper-core/module_init.hpp>
#include <cstdint>
#include <memory>

namespace enums {

// Runs the module's top level, once. Exported functions, constructors,
// static functions, and accessors run it first, so calling it is
// optional.
void global_init_link();

struct LinkStep;

struct LinkStep : public std::enable_shared_from_this<LinkStep> {
 private:
  struct temper_statics {
    static temper::core::GlobalSlot<std::shared_ptr<LinkStep>> Wait;
    static temper::core::GlobalSlot<std::shared_ptr<LinkStep>> SendTest;
    static temper::core::GlobalSlot<std::shared_ptr<LinkStep>> Close;
  };
  friend void global_init_link();

 public:
  int32_t ordinal;
  temper::core::Str name;
  static std::shared_ptr<LinkStep> const & Wait();
  static std::shared_ptr<LinkStep> const & SendTest();
  static std::shared_ptr<LinkStep> const & Close();
  static std::shared_ptr<LinkStep> make(int32_t ordinal, temper::core::Str const & name);
  bool eq(std::shared_ptr<LinkStep> const & other) const;
  bool get_ends() const;
  static std::shared_ptr<LinkStep> fromCode(int32_t code);
  int32_t get_ordinal() const;
  temper::core::Str get_name() const;
};

}  // namespace enums

// link.cpp
#include <enums/link.hpp>

namespace enums {

namespace core = temper::core;

core::GlobalSlot<std::shared_ptr<LinkStep>> LinkStep::temper_statics::Wait;

std::shared_ptr<LinkStep> const & LinkStep::Wait() {
  global_init_link();
  return LinkStep::temper_statics::Wait.value;
}

core::GlobalSlot<std::shared_ptr<LinkStep>> LinkStep::temper_statics::SendTest;

std::shared_ptr<LinkStep> const & LinkStep::SendTest() {
  global_init_link();
  return LinkStep::temper_statics::SendTest.value;
}

core::GlobalSlot<std::shared_ptr<LinkStep>> LinkStep::temper_statics::Close;

std::shared_ptr<LinkStep> const & LinkStep::Close() {
  global_init_link();
  return LinkStep::temper_statics::Close.value;
}

std::shared_ptr<LinkStep> LinkStep::make(int32_t ordinal, core::Str const & name) {
  std::shared_ptr<LinkStep> self = std::make_shared<LinkStep>();
  self->ordinal = ordinal;
  self->name = name;
  return self;
}

bool LinkStep::eq(std::shared_ptr<LinkStep> const & other) const {
  return this->ordinal == other->ordinal;
}

bool LinkStep::get_ends() const {
  std::shared_ptr<LinkStep const> self = shared_from_this();
  return self->eq(LinkStep::temper_statics::Close.value);
}

std::shared_ptr<LinkStep> LinkStep::fromCode(int32_t code) {
  global_init_link();
  if (code == 0) {
    return LinkStep::temper_statics::Wait.value;
  } else if (code == 1) {
    return LinkStep::temper_statics::SendTest.value;
  } else if (code == 2) {
    return LinkStep::temper_statics::Close.value;
  } else {
    return nullptr;
  }
}

int32_t LinkStep::get_ordinal() const {
  return this->ordinal;
}

core::Str LinkStep::get_name() const {
  return this->name;
}

void global_init_link() {
  core::init_once([] {
    LinkStep::temper_statics::Wait.construct();
    LinkStep::temper_statics::SendTest.construct();
    LinkStep::temper_statics::Close.construct();
    LinkStep::temper_statics::Wait.value = LinkStep::make(0, TEMPER_STR("Wait"));
    LinkStep::temper_statics::SendTest.value = LinkStep::make(1, TEMPER_STR("SendTest"));
    LinkStep::temper_statics::Close.value = LinkStep::make(2, TEMPER_STR("Close"));
  });
}

}  // namespace enums

// init.hpp
#pragma once

#include <temper-core/any_value.hpp>
#include <temper-core/str.hpp>
#include <temper-core/module_init.hpp>
#include <cstdint>
#include <memory>
#include <enums/link.hpp>

namespace enums {

// Runs the module's top level, once. Exported functions, constructors,
// static functions, and accessors run it first, so calling it is
// optional.
void global_init_init();

struct Described;
struct Level;
struct Word;
struct Side;
struct Gear;

struct Described : public virtual temper::core::AnyValueBase {
  virtual temper::core::Str describe() const = 0;
};

struct Level : public virtual Described {
 private:
  struct temper_statics {
    static temper::core::GlobalSlot<std::shared_ptr<Level>> Low;
    static temper::core::GlobalSlot<std::shared_ptr<Level>> Middle;
    static temper::core::GlobalSlot<std::shared_ptr<Level>> High;
  };
  friend void global_init_init();

 public:
  int32_t ordinal;
  temper::core::Str name;
  static std::shared_ptr<Level> const & Low();
  static std::shared_ptr<Level> const & Middle();
  static std::shared_ptr<Level> const & High();
  static std::shared_ptr<Level> make(int32_t ordinal, temper::core::Str const & name);
  bool eq(std::shared_ptr<Level> const & other) const;
  std::shared_ptr<Level> next();
  temper::core::Str describe() const override;
  int32_t get_ordinal() const;
  temper::core::Str get_name() const;
};

struct Word : public std::enable_shared_from_this<Word> {
 private:
  struct temper_statics {
    static temper::core::GlobalSlot<std::shared_ptr<Word>> None;
    static temper::core::GlobalSlot<std::shared_ptr<Word>> Default;
    static temper::core::GlobalSlot<std::shared_ptr<Word>> True;
    static temper::core::GlobalSlot<std::shared_ptr<Word>> Self;
  };
  friend void global_init_init();

 public:
  int32_t ordinal;
  temper::core::Str name;
  static std::shared_ptr<Word> const & None();
  static std::shared_ptr<Word> const & Default();
  static std::shared_ptr<Word> const & True();
  static std::shared_ptr<Word> const & Self();
  static std::shared_ptr<Word> make(int32_t ordinal, temper::core::Str const & name);
  bool eq(std::shared_ptr<Word> const & other) const;
  int32_t get_ordinal() const;
  temper::core::Str get_name() const;
};

struct Side : public std::enable_shared_from_this<Side> {
 private:
  struct temper_statics {
    static temper::core::GlobalSlot<std::shared_ptr<Side>> Left;
    static temper::core::GlobalSlot<std::shared_ptr<Side>> Right;
  };
  friend void global_init_init();

 public:
  int32_t ordinal;
  temper::core::Str name;
  static std::shared_ptr<Side> const & Left();
  static std::shared_ptr<Side> const & Right();
  static std::shared_ptr<Side> make(int32_t ordinal, temper::core::Str const & name);
  bool eq(std::shared_ptr<Side> const & other) const;
  int32_t get_ordinal() const;
  temper::core::Str get_name() const;
};

struct Gear : public std::enable_shared_from_this<Gear> {
 private:
  struct temper_statics {
    static temper::core::GlobalSlot<std::shared_ptr<Gear>> Park;
    static temper::core::GlobalSlot<std::shared_ptr<Gear>> Drive;
  };
  friend void global_init_init();

 public:
  int32_t ordinal;
  temper::core::Str name;
  static std::shared_ptr<Gear> const & Park();
  static std::shared_ptr<Gear> const & Drive();
  static std::shared_ptr<Gear> make(int32_t ordinal, temper::core::Str const & name);
  bool eq(std::shared_ptr<Gear> const & other) const;
  int32_t get_ordinal() const;
  temper::core::Str get_name() const;
};

}  // namespace enums

// init.cpp
#include <enums/init.hpp>

#include <temper-core/base_types.hpp>
#include <temper-core/list.hpp>
#include <temper-core/casting.hpp>
#include <temper-core/boolean.hpp>
#include <temper-core/console.hpp>
#include <string>
#include <vector>

namespace enums {

namespace core = temper::core;

core::GlobalSlot<std::shared_ptr<Level>> Level::temper_statics::Low;

std::shared_ptr<Level> const & Level::Low() {
  global_init_init();
  return Level::temper_statics::Low.value;
}

core::GlobalSlot<std::shared_ptr<Level>> Level::temper_statics::Middle;

std::shared_ptr<Level> const & Level::Middle() {
  global_init_init();
  return Level::temper_statics::Middle.value;
}

core::GlobalSlot<std::shared_ptr<Level>> Level::temper_statics::High;

std::shared_ptr<Level> const & Level::High() {
  global_init_init();
  return Level::temper_statics::High.value;
}

std::shared_ptr<Level> Level::make(int32_t ordinal, core::Str const & name) {
  std::shared_ptr<Level> self = std::make_shared<Level>();
  self->ordinal = ordinal;
  self->name = name;
  return self;
}

bool Level::eq(std::shared_ptr<Level> const & other) const {
  return this->ordinal == other->ordinal;
}

std::shared_ptr<Level> Level::next() {
  std::shared_ptr<Level> self = std::shared_ptr<Level>(shared_from_this(), this);
  std::shared_ptr<Level> subject = self;
  if (subject->eq(Level::temper_statics::Low.value)) {
    return Level::temper_statics::Middle.value;
  } else {
    return Level::temper_statics::High.value;
  }
}

core::Str Level::describe() const {
  return "level " + this->name;
}

int32_t Level::get_ordinal() const {
  return this->ordinal;
}

core::Str Level::get_name() const {
  return this->name;
}

core::GlobalSlot<std::shared_ptr<Word>> Word::temper_statics::None;

std::shared_ptr<Word> const & Word::None() {
  global_init_init();
  return Word::temper_statics::None.value;
}

core::GlobalSlot<std::shared_ptr<Word>> Word::temper_statics::Default;

std::shared_ptr<Word> const & Word::Default() {
  global_init_init();
  return Word::temper_statics::Default.value;
}

core::GlobalSlot<std::shared_ptr<Word>> Word::temper_statics::True;

std::shared_ptr<Word> const & Word::True() {
  global_init_init();
  return Word::temper_statics::True.value;
}

core::GlobalSlot<std::shared_ptr<Word>> Word::temper_statics::Self;

std::shared_ptr<Word> const & Word::Self() {
  global_init_init();
  return Word::temper_statics::Self.value;
}

std::shared_ptr<Word> Word::make(int32_t ordinal, core::Str const & name) {
  std::shared_ptr<Word> self = std::make_shared<Word>();
  self->ordinal = ordinal;
  self->name = name;
  return self;
}

bool Word::eq(std::shared_ptr<Word> const & other) const {
  return this->ordinal == other->ordinal;
}

int32_t Word::get_ordinal() const {
  return this->ordinal;
}

core::Str Word::get_name() const {
  return this->name;
}

static core::Str say(std::shared_ptr<Described> const & d) {
  return d->describe();
}

static core::Str act(std::shared_ptr<LinkStep> const & a) {
  if (a->eq(LinkStep::Wait()) || a->eq(LinkStep::SendTest())) {
    return "keep " + a->name;
  } else if (a->eq(LinkStep::Close())) {
    return TEMPER_STR("close");
  } else {
    core::panic();
  }
}

core::GlobalSlot<std::shared_ptr<Side>> Side::temper_statics::Left;

std::shared_ptr<Side> const & Side::Left() {
  global_init_init();
  return Side::temper_statics::Left.value;
}

core::GlobalSlot<std::shared_ptr<Side>> Side::temper_statics::Right;

std::shared_ptr<Side> const & Side::Right() {
  global_init_init();
  return Side::temper_statics::Right.value;
}

std::shared_ptr<Side> Side::make(int32_t ordinal, core::Str const & name) {
  std::shared_ptr<Side> self = std::make_shared<Side>();
  self->ordinal = ordinal;
  self->name = name;
  return self;
}

bool Side::eq(std::shared_ptr<Side> const & other) const {
  return this->ordinal == other->ordinal;
}

int32_t Side::get_ordinal() const {
  return this->ordinal;
}

core::Str Side::get_name() const {
  return this->name;
}

static core::Str local() {
  return Side::Left()->name + " " + std::to_string(Side::Right()->ordinal);
}

core::GlobalSlot<std::shared_ptr<Gear>> Gear::temper_statics::Park;

std::shared_ptr<Gear> const & Gear::Park() {
  global_init_init();
  return Gear::temper_statics::Park.value;
}

core::GlobalSlot<std::shared_ptr<Gear>> Gear::temper_statics::Drive;

std::shared_ptr<Gear> const & Gear::Drive() {
  global_init_init();
  return Gear::temper_statics::Drive.value;
}

std::shared_ptr<Gear> Gear::make(int32_t ordinal, core::Str const & name) {
  std::shared_ptr<Gear> self = std::make_shared<Gear>();
  self->ordinal = ordinal;
  self->name = name;
  return self;
}

bool Gear::eq(std::shared_ptr<Gear> const & other) const {
  return this->ordinal == other->ordinal;
}

int32_t Gear::get_ordinal() const {
  return this->ordinal;
}

core::Str Gear::get_name() const {
  return this->name;
}

void global_init_init() {
  core::init_once([] {
    Level::temper_statics::Low.construct();
    Level::temper_statics::Middle.construct();
    Level::temper_statics::High.construct();
    Word::temper_statics::None.construct();
    Word::temper_statics::Default.construct();
    Word::temper_statics::True.construct();
    Word::temper_statics::Self.construct();
    Side::temper_statics::Left.construct();
    Side::temper_statics::Right.construct();
    Gear::temper_statics::Park.construct();
    Gear::temper_statics::Drive.construct();
    global_init_link();
    std::shared_ptr<core::Console::Type> console = core::Console::get_console();
    Level::temper_statics::Low.value = Level::make(0, TEMPER_STR("Low"));
    Level::temper_statics::Middle.value = Level::make(1, TEMPER_STR("Middle"));
    Level::temper_statics::High.value = Level::make(2, TEMPER_STR("High"));
    Word::temper_statics::None.value = Word::make(0, TEMPER_STR("None"));
    Word::temper_statics::Default.value = Word::make(1, TEMPER_STR("Default"));
    Word::temper_statics::True.value = Word::make(2, TEMPER_STR("True"));
    Word::temper_statics::Self.value = Word::make(3, TEMPER_STR("Self"));
    Side::temper_statics::Left.value = Side::make(0, TEMPER_STR("Left"));
    Side::temper_statics::Right.value = Side::make(1, TEMPER_STR("Right"));
    Gear::temper_statics::Park.value = Gear::make(0, TEMPER_STR("Park"));
    Gear::temper_statics::Drive.value = Gear::make(1, TEMPER_STR("Drive"));
    std::shared_ptr<std::vector<std::shared_ptr<Level>>> levels = core::List::make<std::shared_ptr<Level>>(Level::temper_statics::High.value, Level::temper_statics::Low.value);
    core::Console::log(console, core::List::join(levels, TEMPER_STR(" "), [](std::shared_ptr<Level> l) -> core::Str { return l->name + "=" + std::to_string(l->ordinal); }));
    core::Console::log(console, core::Boolean::toString(core::List::get<std::shared_ptr<Level>>(levels, 1)->eq(Level::temper_statics::Low.value)) + " " + core::Boolean::toString(core::List::get<std::shared_ptr<Level>>(levels, 0)->eq(Level::temper_statics::Low.value)) + " " + core::Boolean::toString(!core::List::get<std::shared_ptr<Level>>(levels, 0)->eq(Level::temper_statics::Low.value)));
    core::Console::log(console, enums::say(core::to_base<Described>(Level::temper_statics::Low.value)) + ", " + enums::say(core::to_base<Described>(Level::temper_statics::Low.value->next())) + ", " + enums::say(core::to_base<Described>(Level::temper_statics::Middle.value->next())));
    core::Str string = enums::act(LinkStep::SendTest());
    core::Console::log(console, string + " " + enums::act(LinkStep::Close()) + " " + core::Boolean::toString(LinkStep::Close()->get_ends()) + " " + core::Boolean::toString(LinkStep::Wait()->get_ends()));
    std::shared_ptr<LinkStep> found = LinkStep::fromCode(1);
    std::shared_ptr<LinkStep> missing = LinkStep::fromCode(9);
    core::Console::log(console, (found != nullptr ? found->name : TEMPER_STR("?")) + " " + core::Boolean::toString(missing == nullptr));
    core::Console::log(console, Word::temper_statics::None.value->name + " " + std::to_string(Word::temper_statics::Default.value->ordinal) + " " + core::Boolean::toString(Word::temper_statics::True.value->eq(Word::temper_statics::Self.value)) + " " + local());
    core::Console::log(console, core::Boolean::toString(Gear::temper_statics::Park.value->eq(Gear::temper_statics::Drive.value)));
  });
}

}  // namespace enums

// main.cpp
#include "enums/link.hpp"
#include "enums/init.hpp"
#include "temper-core/stack_trace.hpp"

int main() {
  temper::core::install_stack_traces();
  enums::global_init_link();
  enums::global_init_init();
}

// CMakeLists.txt
# Generated by Temper.
cmake_minimum_required(VERSION 3.10)
project(enums LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 14)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
find_package(Threads REQUIRED)

add_library(enums link.cpp init.cpp)
target_include_directories(enums PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/..)
target_link_libraries(enums PUBLIC Threads::Threads)

# Stack traces for the programs, not the library (temper-core/stack_trace.hpp).
include(${CMAKE_CURRENT_SOURCE_DIR}/../temper-core/stack_trace.cmake)
add_executable(enums-main main.cpp)
target_link_libraries(enums-main PRIVATE enums)
temper_stack_traces(enums-main)

