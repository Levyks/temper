// init.hpp
#pragma once

#include <temper-core/any_value.hpp>
#include <temper-core/str.hpp>
#include <cstdint>
#include <memory>

namespace sealed_whens {

// Runs the module's top level, once. Exported functions, constructors,
// static functions, and accessors run it first, so calling it is
// optional.
void global_init_init();

struct Shape;
struct Dot;
struct Line;
struct Namer;
struct Body;
struct Sheet;
struct Wire;
struct Solid;
struct Cube;
struct Ball;
template <class T>
struct Outcome;
template <class T>
struct Done;
template <class T>
struct Failed;

struct Shape : public virtual temper::core::AnyValueBase {
  virtual int32_t get_size() const = 0;
};

struct Dot : public virtual Shape {
  int32_t size;
  static std::shared_ptr<Dot> make(int32_t size);
  int32_t get_size() const override;
};

struct Line : public virtual Shape {
  int32_t size;
  static std::shared_ptr<Line> make(int32_t size);
  int32_t get_size() const override;
};

struct Namer : public std::enable_shared_from_this<Namer> {
  static std::shared_ptr<Namer> make();
  temper::core::Str name(std::shared_ptr<Shape> const & s) const;
};

struct Body : public virtual temper::core::AnyValueBase {};

struct Sheet : public virtual Body {
  static std::shared_ptr<Sheet> make();
};

struct Wire : public virtual Body {
  static std::shared_ptr<Wire> make();
};

struct Solid : public virtual Body {};

struct Cube : public virtual Solid {
  static std::shared_ptr<Cube> make();
};

struct Ball : public virtual Solid {
  static std::shared_ptr<Ball> make();
};

template <class T>
struct Outcome : public virtual temper::core::AnyValueBase {};

template <class T>
struct Done : public virtual Outcome<T> {
  T value;
  static std::shared_ptr<Done<T>> make(T value);
  T get_value() const;
};

template <class T>
struct Failed : public virtual Outcome<T> {
  temper::core::Str why;
  static std::shared_ptr<Failed<T>> make(temper::core::Str const & why);
  temper::core::Str get_why() const;
};

template <class T>
std::shared_ptr<Done<T>> Done<T>::make(T value) {
  std::shared_ptr<Done<T>> self = std::make_shared<Done<T>>();
  self->value = value;
  return self;
}

template <class T>
T Done<T>::get_value() const {
  return this->value;
}

template <class T>
std::shared_ptr<Failed<T>> Failed<T>::make(temper::core::Str const & why) {
  std::shared_ptr<Failed<T>> self = std::make_shared<Failed<T>>();
  self->why = why;
  return self;
}

template <class T>
temper::core::Str Failed<T>::get_why() const {
  return this->why;
}

}  // namespace sealed_whens

// init.cpp
#include <sealed-whens/init.hpp>

#include <temper-core/base_types.hpp>
#include <temper-core/module_init.hpp>
#include <temper-core/casting.hpp>
#include <temper-core/int.hpp>
#include <temper-core/console.hpp>
#include <string>

namespace sealed_whens {

namespace core = temper::core;

std::shared_ptr<Dot> Dot::make(int32_t size) {
  std::shared_ptr<Dot> self = std::make_shared<Dot>();
  self->size = size;
  return self;
}

int32_t Dot::get_size() const {
  return this->size;
}

std::shared_ptr<Line> Line::make(int32_t size) {
  std::shared_ptr<Line> self = std::make_shared<Line>();
  self->size = size;
  return self;
}

int32_t Line::get_size() const {
  return this->size;
}

static std::shared_ptr<Shape> shapeOf(int32_t n) {
  if (n > 1) {
    return core::to_base<Shape>(Line::make(n));
  } else {
    return core::to_base<Shape>(Dot::make(n));
  }
}

static core::Str named(std::shared_ptr<Shape> const & s) {
  core::Str name = dynamic_cast<Dot const *>(s.get()) != nullptr ? TEMPER_STR("dot") : dynamic_cast<Line const *>(s.get()) != nullptr ? TEMPER_STR("line") : core::panic<core::Str>();
  return name;
}

static core::Str pair(std::shared_ptr<Shape> const & s, std::shared_ptr<Shape> const & t) {
  if (dynamic_cast<Dot const *>(s.get()) != nullptr) {
    if (dynamic_cast<Dot const *>(t.get()) != nullptr) {
      return TEMPER_STR("dd");
    } else if (dynamic_cast<Line const *>(t.get()) != nullptr) {
      return TEMPER_STR("dl");
    } else {
      core::panic();
    }
  } else if (dynamic_cast<Line const *>(s.get()) != nullptr) {
    return TEMPER_STR("l");
  } else {
    core::panic();
  }
}

static int32_t doubled(int32_t n) {
  return core::Int::mul(n, 2);
}

static int32_t code(std::shared_ptr<Shape> const & s, bool early) {
  if (early) {
    return dynamic_cast<Dot const *>(s.get()) != nullptr ? 1 : dynamic_cast<Line const *>(s.get()) != nullptr ? 2 : core::panic<int32_t>();
  }
  if (s->get_size() > 1) {
    if (dynamic_cast<Dot const *>(s.get()) != nullptr) {
      return 10;
    } else if (dynamic_cast<Line const *>(s.get()) != nullptr) {
      return 20;
    } else {
      core::panic();
    }
  } else {
    return doubled(dynamic_cast<Dot const *>(s.get()) != nullptr ? 3 : dynamic_cast<Line const *>(s.get()) != nullptr ? 4 : core::panic<int32_t>());
  }
}

std::shared_ptr<Namer> Namer::make() {
  std::shared_ptr<Namer> self = std::make_shared<Namer>();
  return self;
}

core::Str Namer::name(std::shared_ptr<Shape> const & s) const {
  if (dynamic_cast<Dot const *>(s.get()) != nullptr) {
    return TEMPER_STR("a dot");
  } else if (dynamic_cast<Line const *>(s.get()) != nullptr) {
    return TEMPER_STR("a line");
  } else {
    core::panic();
  }
}

std::shared_ptr<Sheet> Sheet::make() {
  std::shared_ptr<Sheet> self = std::make_shared<Sheet>();
  return self;
}

std::shared_ptr<Wire> Wire::make() {
  std::shared_ptr<Wire> self = std::make_shared<Wire>();
  return self;
}

std::shared_ptr<Cube> Cube::make() {
  std::shared_ptr<Cube> self = std::make_shared<Cube>();
  return self;
}

std::shared_ptr<Ball> Ball::make() {
  std::shared_ptr<Ball> self = std::make_shared<Ball>();
  return self;
}

static core::Str kind(std::shared_ptr<Body> const & b) {
  if (b == nullptr) {
    return TEMPER_STR("none");
  } else if (dynamic_cast<Sheet const *>(b.get()) != nullptr || dynamic_cast<Wire const *>(b.get()) != nullptr) {
    return TEMPER_STR("thin");
  } else if (dynamic_cast<Cube const *>(b.get()) != nullptr) {
    return TEMPER_STR("cube");
  } else if (dynamic_cast<Ball const *>(b.get()) != nullptr) {
    return TEMPER_STR("ball");
  } else {
    core::panic();
  }
}

static core::Str told(std::shared_ptr<Outcome<int32_t>> const & o) {
  if (dynamic_cast<Done<int32_t> const *>(o.get()) != nullptr) {
    return "done " + std::to_string(core::checked_cast<Done<int32_t>>(o)->value);
  } else if (dynamic_cast<Failed<int32_t> const *>(o.get()) != nullptr) {
    return core::checked_cast<Failed<int32_t>>(o)->why;
  } else {
    core::panic();
  }
}

void global_init_init() {
  core::init_once([] {
    std::shared_ptr<core::Console::Type> console = core::Console::get_console();
    std::shared_ptr<Shape> dot = shapeOf(1);
    std::shared_ptr<Shape> line = shapeOf(2);
    core::Str string = sealed_whens::named(dot);
    core::Str value2 = sealed_whens::named(line);
    core::Str value3 = sealed_whens::pair(dot, line);
    core::Console::log(console, string + " " + value2 + " " + value3 + " " + sealed_whens::pair(line, dot));
    int32_t int32 = sealed_whens::code(line, true);
    int32_t value4 = sealed_whens::code(dot, false);
    int32_t value5 = sealed_whens::code(line, false);
    core::Console::log(console, std::to_string(int32) + " " + std::to_string(value4) + " " + std::to_string(value5) + " " + Namer::make()->name(line));
    core::Str value6 = sealed_whens::kind(nullptr);
    core::Str value7 = sealed_whens::kind(core::to_base<Body>(Wire::make()));
    core::Str value8 = sealed_whens::kind(core::to_base<Body>(Cube::make()));
    core::Console::log(console, value6 + " " + value7 + " " + value8 + " " + sealed_whens::kind(core::to_base<Body>(Ball::make())));
    core::Str value9 = sealed_whens::told(core::to_base<Outcome<int32_t>>(Done<int32_t>::make(7)));
    core::Console::log(console, value9 + ", " + sealed_whens::told(core::to_base<Outcome<int32_t>>(Failed<int32_t>::make(TEMPER_STR("failed")))));
  });
}

}  // namespace sealed_whens
