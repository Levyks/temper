// init.hpp
#pragma once

#include <std/binary.hpp>

namespace binary_std_core_bodies {

// Runs the module's top level, once. Exported functions, constructors,
// static functions, and accessors run it first, so calling it is
// optional.
void global_init_init();

}  // namespace binary_std_core_bodies

// init.cpp
#include <binary-std-core-bodies/init.hpp>

#include <temper-core/str.hpp>
#include <temper-core/list.hpp>
#include <temper-core/module_init.hpp>
#include <temper-core/casting.hpp>
#include <temper-core/boolean.hpp>
#include <temper-core/int.hpp>
#include <temper-core/int64.hpp>
#include <temper-core/console.hpp>
#include <temper-core/string_builder.hpp>
#include <temper-core/bytes.hpp>
#include <temper-core/failure.hpp>
#include <cstdint>
#include <memory>
#include <string>
#include <vector>

namespace binary_std_core_bodies {

namespace core = temper::core;

static std::shared_ptr<std::vector<uint8_t> const> bytesOf(std::shared_ptr<std::vector<int32_t>> const & values) {
  std::shared_ptr<std::vector<uint8_t>> b = core::BytesBuilder::make();
  int32_t length = core::List::length<int32_t>(values);
  int32_t i = 0;
  while (i < length) {
    int32_t v = core::List::get<int32_t>(values, i);
    i = core::Int::add(i, 1);
    core::BytesBuilder::appendU8(b, v);
  }
  return core::BytesBuilder::toBytes(b);
}

static core::Str hexError(core::Str const & text) {
  auto fromHexResult = temper_std::fromHex(text);
  if (fromHexResult.has_value()) {
    return temper_std::toHex(*fromHexResult);
  } else {
    std::shared_ptr<temper_std::BinaryError> e = fromHexResult.error();
    return e->get_message();
  }
}

static core::Str base64Error(core::Str const & text) {
  auto fromBase64Result = temper_std::fromBase64(text);
  if (fromBase64Result.has_value()) {
    return temper_std::toHex(*fromBase64Result);
  } else {
    std::shared_ptr<temper_std::BinaryError> e = fromBase64Result.error();
    return e->get_message();
  }
}

void global_init_init() {
  core::init_once([] {
    temper_std::global_init_binary();
    std::shared_ptr<core::Console::Type> console = core::Console::get_console();
    {
      int32_t n = 0;
      while (n <= 6) {
        std::shared_ptr<std::vector<uint8_t> const> bytes = core::Bytes::slice(core::Bytes::toUtf8(TEMPER_STR("foobar")), 0, n);
        core::Str base64 = temper_std::toBase64(bytes);
        std::shared_ptr<std::vector<uint8_t> const> back;
        auto fromBase64Result = temper_std::fromBase64(base64);
        if (fromBase64Result.has_value()) {
          back = *fromBase64Result;
        } else {
          back = binary_std_core_bodies::bytesOf(core::List::make<int32_t>(238));
        }
        core::Str digits = temper_std::toHex(bytes);
        std::shared_ptr<std::vector<uint8_t> const> again;
        auto fromHexResult = temper_std::fromHex(digits);
        if (fromHexResult.has_value()) {
          again = *fromHexResult;
        } else {
          again = binary_std_core_bodies::bytesOf(core::List::make<int32_t>(238));
        }
        bool eq = core::Bytes::eq(back, bytes);
        core::Console::log(console, "[" + base64 + "] [" + digits + "] " + core::Boolean::toString(eq) + " " + core::Boolean::toString(core::Bytes::eq(again, bytes)));
        n = core::Int::add(n, 1);
      }
    }
    std::shared_ptr<std::vector<uint8_t> const> foobar = core::Bytes::toUtf8(TEMPER_STR("foobar"));
    std::shared_ptr<std::vector<uint8_t> const> upper;
    auto fromHexResult2 = temper_std::fromHex(TEMPER_STR("666F6F626172"));
    if (fromHexResult2.has_value()) {
      upper = *fromHexResult2;
    } else {
      upper = binary_std_core_bodies::bytesOf(core::List::make<int32_t>());
    }
    core::Console::log(console, core::Boolean::toString(core::Bytes::eq(upper, foobar)));
    std::shared_ptr<std::vector<core::Str>> list = core::List::make<core::Str>(TEMPER_STR("Zm9v YmFy"), TEMPER_STR("Zg="), TEMPER_STR("Zg==="), TEMPER_STR("Zm9vYg==Zg=="), TEMPER_STR("Zh=="), TEMPER_STR("Zm8_"), TEMPER_STR("Z"));
    int32_t length = core::List::length<core::Str>(list);
    int32_t i3 = 0;
    while (i3 < length) {
      core::Str text = core::List::get<core::Str>(list, i3);
      i3 = core::Int::add(i3, 1);
      std::shared_ptr<std::vector<uint8_t> const> value2;
      auto fromBase64Result2 = temper_std::fromBase64(text);
      if (fromBase64Result2.has_value()) {
        value2 = *fromBase64Result2;
      } else {
        value2 = binary_std_core_bodies::bytesOf(core::List::make<int32_t>());
      }
      core::Console::log(console, text + ": " + std::to_string(core::Bytes::length(value2)));
    }
    std::shared_ptr<std::vector<uint8_t> const> ff = binary_std_core_bodies::bytesOf(core::List::make<int32_t>(255, 254));
    std::shared_ptr<std::vector<uint8_t> const> urlDecoded;
    auto fromBase64UrlResult = temper_std::fromBase64Url(TEMPER_STR("__4"));
    if (fromBase64UrlResult.has_value()) {
      urlDecoded = *fromBase64UrlResult;
    } else {
      urlDecoded = binary_std_core_bodies::bytesOf(core::List::make<int32_t>());
    }
    std::shared_ptr<std::vector<uint8_t> const> urlPadded;
    auto fromBase64UrlResult2 = temper_std::fromBase64Url(TEMPER_STR("__4="));
    if (fromBase64UrlResult2.has_value()) {
      urlPadded = *fromBase64UrlResult2;
    } else {
      urlPadded = binary_std_core_bodies::bytesOf(core::List::make<int32_t>());
    }
    core::Str value3 = temper_std::toBase64(ff);
    core::Str base64Url = temper_std::toBase64Url(ff);
    core::Str hex = temper_std::toHex(urlDecoded);
    core::Console::log(console, value3 + " " + base64Url + " " + hex + " " + std::to_string(core::Bytes::length(urlPadded)));
    std::shared_ptr<std::vector<uint8_t> const> odd;
    auto fromHexResult3 = temper_std::fromHex(TEMPER_STR("abc"));
    if (fromHexResult3.has_value()) {
      odd = *fromHexResult3;
    } else {
      odd = binary_std_core_bodies::bytesOf(core::List::make<int32_t>());
    }
    std::shared_ptr<std::vector<uint8_t> const> spaced;
    auto fromHexResult4 = temper_std::fromHex(TEMPER_STR("ab cd"));
    if (fromHexResult4.has_value()) {
      spaced = *fromHexResult4;
    } else {
      spaced = binary_std_core_bodies::bytesOf(core::List::make<int32_t>());
    }
    std::shared_ptr<std::vector<uint8_t> const> mixed;
    auto fromHexResult5 = temper_std::fromHex(TEMPER_STR("ABcd"));
    if (fromHexResult5.has_value()) {
      mixed = *fromHexResult5;
    } else {
      mixed = binary_std_core_bodies::bytesOf(core::List::make<int32_t>());
    }
    int32_t int32 = core::Bytes::length(odd);
    int32_t value4 = core::Bytes::length(spaced);
    core::Console::log(console, std::to_string(int32) + " " + std::to_string(value4) + " " + temper_std::toHex(mixed));
    std::shared_ptr<std::vector<uint8_t>> out = core::BytesBuilder::make();
    temper_std::appendUleb128(out, int64_t{624485});
    temper_std::appendUleb128(out, int64_t{150});
    temper_std::appendUleb128(out, int64_t{-1});
    std::shared_ptr<std::vector<int64_t>> list2 = core::List::make<int64_t>(int64_t{0}, int64_t{-1}, int64_t{1}, int64_t{-2}, int64_t{2147483647}, int64_t{-2147483648LL});
    int32_t length2 = core::List::length<int64_t>(list2);
    int32_t i4 = 0;
    while (i4 < length2) {
      int64_t v = core::List::get<int64_t>(list2, i4);
      i4 = core::Int::add(i4, 1);
      temper_std::appendZigzag(out, v);
    }
    std::shared_ptr<std::vector<uint8_t> const> varints = core::BytesBuilder::toBytes(out);
    core::Console::log(console, temper_std::toHex(varints));
    std::shared_ptr<temper_std::BytesReader> reader = temper_std::BytesReader::make(varints);
    int64_t value5;
    auto readUleb128Result = reader->readUleb128();
    if (readUleb128Result.has_value()) {
      value5 = *readUleb128Result;
    } else {
      value5 = int64_t{-9};
    }
    core::Str value = std::to_string(value5) + " ";
    int64_t value6;
    auto readUleb128Result2 = reader->readUleb128();
    if (readUleb128Result2.has_value()) {
      value6 = *readUleb128Result2;
    } else {
      value6 = int64_t{-9};
    }
    core::Str string = value + std::to_string(value6) + " ";
    int64_t value7;
    auto readUleb128Result3 = reader->readUleb128();
    if (readUleb128Result3.has_value()) {
      value7 = *readUleb128Result3;
    } else {
      value7 = int64_t{-9};
    }
    core::Str unsignedString = temper_std::toUnsignedString(value7);
    core::Console::log(console, string + unsignedString + " " + std::to_string(reader->get_position()));
    std::shared_ptr<std::string> zigzags = core::StringBuilder::make();
    int32_t i = 0;
    while (i < 6) {
      int64_t value8;
      auto readZigzagResult = reader->readZigzag();
      if (readZigzagResult.has_value()) {
        value8 = *readZigzagResult;
      } else {
        value8 = int64_t{-9};
      }
      core::StringBuilder::append(zigzags, " " + std::to_string(value8));
      i = core::Int::add(i, 1);
    }
    core::Str value9 = core::StringBuilder::toString(zigzags);
    core::Console::log(console, "zigzag:" + value9 + " " + std::to_string(reader->get_remaining()));
    int64_t int64 = temper_std::zigzagEncode(int64_t{2147483647});
    int64_t value10 = temper_std::zigzagEncode(int64_t{-2147483648LL});
    core::Console::log(console, std::to_string(int64) + " " + std::to_string(value10) + " " + std::to_string(temper_std::zigzagDecode(int64_t{4294967295})));
    std::shared_ptr<std::vector<uint8_t>> sixtyFiveBits = core::BytesBuilder::make();
    int32_t i2 = 0;
    while (i2 < 9) {
      core::BytesBuilder::appendU8(sixtyFiveBits, 128);
      i2 = core::Int::add(i2, 1);
    }
    core::BytesBuilder::appendU8(sixtyFiveBits, 2);
    std::shared_ptr<temper_std::BytesReader> tooLong = temper_std::BytesReader::make(core::BytesBuilder::toBytes(sixtyFiveBits));
    std::shared_ptr<temper_std::BytesReader> truncated = temper_std::BytesReader::make(binary_std_core_bodies::bytesOf(core::List::make<int32_t>(1, 229, 142)), 1);
    int64_t value11;
    auto readUleb128Result4 = tooLong->readUleb128();
    if (readUleb128Result4.has_value()) {
      value11 = *readUleb128Result4;
    } else {
      value11 = int64_t{-9};
    }
    core::Str string2 = std::to_string(value11) + " " + std::to_string(tooLong->get_position()) + " ";
    int64_t value12;
    auto readUleb128Result5 = truncated->readUleb128();
    if (readUleb128Result5.has_value()) {
      value12 = *readUleb128Result5;
    } else {
      value12 = int64_t{-9};
    }
    core::Console::log(console, string2 + std::to_string(value12) + " " + std::to_string(truncated->get_position()));
    std::shared_ptr<temper_std::BytesReader> r = temper_std::BytesReader::make(binary_std_core_bodies::bytesOf(core::List::make<int32_t>(1, 2, 3, 4, 5)));
    int32_t value13;
    auto readU16BeResult = r->readU16Be();
    if (readU16BeResult.has_value()) {
      value13 = *readU16BeResult;
    } else {
      value13 = -1;
    }
    core::Str string5 = std::to_string(value13) + " ";
    int32_t value14;
    auto readU16LeResult = r->readU16Le();
    if (readU16LeResult.has_value()) {
      value14 = *readU16LeResult;
    } else {
      value14 = -1;
    }
    core::Str string4 = string5 + std::to_string(value14) + " ";
    int32_t value15;
    auto readU16BeResult2 = r->readU16Be();
    if (readU16BeResult2.has_value()) {
      value15 = *readU16BeResult2;
    } else {
      value15 = -1;
    }
    int32_t value16 = r->get_position();
    core::Str string3 = string4 + std::to_string(value15) + " " + std::to_string(value16) + " " + std::to_string(r->get_remaining()) + " ";
    std::shared_ptr<std::vector<uint8_t> const> value17;
    auto readBytesResult = r->readBytes(1);
    if (readBytesResult.has_value()) {
      value17 = *readBytesResult;
    } else {
      value17 = binary_std_core_bodies::bytesOf(core::List::make<int32_t>());
    }
    core::Str value18 = temper_std::toHex(value17);
    core::Console::log(console, string3 + value18 + " " + std::to_string(r->get_remaining()));
    std::shared_ptr<temper_std::BytesReader> past = temper_std::BytesReader::make(binary_std_core_bodies::bytesOf(core::List::make<int32_t>(1)), 5);
    int32_t value19;
    auto readU8Result = past->readU8();
    if (readU8Result.has_value()) {
      value19 = *readU8Result;
    } else {
      value19 = -1;
    }
    int32_t value20 = past->get_position();
    core::Console::log(console, std::to_string(value19) + " " + std::to_string(value20) + " " + std::to_string(past->get_remaining()));
    core::Console::log(console, "abc: " + binary_std_core_bodies::hexError(TEMPER_STR("abc")));
    core::Console::log(console, "ab cd: " + binary_std_core_bodies::hexError(TEMPER_STR("ab cd")));
    std::shared_ptr<std::vector<core::Str>> list3 = core::List::make<core::Str>(TEMPER_STR("Zm9v YmFy"), TEMPER_STR("Z"), TEMPER_STR("Zg"), TEMPER_STR("Zg="), TEMPER_STR("Zg==="), TEMPER_STR("Zm9v="), TEMPER_STR("Zg==Zg=="), TEMPER_STR("Zh=="), TEMPER_STR("Zm9="));
    int32_t length3 = core::List::length<core::Str>(list3);
    int32_t i5 = 0;
    while (i5 < length3) {
      core::Str text2 = core::List::get<core::Str>(list3, i5);
      i5 = core::Int::add(i5, 1);
      core::Console::log(console, text2 + ": " + binary_std_core_bodies::base64Error(text2));
    }
    core::Str value21;
    auto fromBase64UrlResult3 = temper_std::fromBase64Url(TEMPER_STR("Zg=="));
    if (fromBase64UrlResult3.has_value()) {
      value21 = temper_std::toHex(*fromBase64UrlResult3);
    } else {
      std::shared_ptr<temper_std::BinaryError> e = fromBase64UrlResult3.error();
      value21 = e->get_message();
    }
    core::Console::log(console, "Zg== as URL: " + value21);
    std::shared_ptr<temper_std::BytesReader> short_ = temper_std::BytesReader::make(binary_std_core_bodies::bytesOf(core::List::make<int32_t>(1, 2, 3, 128)));
    int32_t before;
    auto readU8Result2 = short_->readU8();
    if (readU8Result2.has_value()) {
      before = *readU8Result2;
    } else {
      core::panic_caused_by(readU8Result2.error());
    }
    static_cast<void>(before);
    core::Str reading;
    auto readU32BeResult = short_->readU32Be();
    if (readU32BeResult.has_value()) {
      reading = std::to_string(*readU32BeResult);
    } else {
      std::shared_ptr<temper_std::Truncated> e2 = readU32BeResult.error();
      reading = e2->get_message() + ", " + std::to_string(e2->needed) + " - " + std::to_string(e2->available);
    }
    core::Console::log(console, reading + ", at " + std::to_string(short_->get_position()));
    auto skipResult = short_->skip(2);
    if (!skipResult.has_value()) {
      core::panic_caused_by(skipResult.error());
    }
    core::Str varint;
    auto readUleb128Result6 = short_->readUleb128();
    if (readUleb128Result6.has_value()) {
      varint = std::to_string(*readUleb128Result6);
    } else {
      std::shared_ptr<temper_std::BinaryError> e3 = readUleb128Result6.error();
      varint = dynamic_cast<temper_std::Truncated const *>(e3.get()) != nullptr ? core::Str("cut short: " + core::checked_cast<temper_std::Truncated>(e3)->get_message()) : e3->get_message();
    }
    core::Console::log(console, varint + ", at " + std::to_string(short_->get_position()));
    core::Str value22;
    auto readZigzagResult2 = tooLong->readZigzag();
    if (readZigzagResult2.has_value()) {
      value22 = std::to_string(*readZigzagResult2);
    } else {
      std::shared_ptr<temper_std::BinaryError> e4 = readZigzagResult2.error();
      value22 = e4->get_message();
    }
    core::Console::log(console, value22 + ", at " + std::to_string(tooLong->get_position()));
    core::Str value23;
    auto readU8Result3 = past->readU8();
    if (readU8Result3.has_value()) {
      value23 = std::to_string(*readU8Result3);
    } else {
      std::shared_ptr<temper_std::Truncated> e5 = readU8Result3.error();
      value23 = e5->get_message();
    }
    core::Console::log(console, value23);
    core::Str value24 = temper_std::toUnsignedString(int64_t{-1});
    int32_t value25 = temper_std::compareUnsigned(int64_t{-1}, int64_t{1});
    int32_t value26 = temper_std::compareUnsigned(int64_t{1}, int64_t{-1});
    core::Console::log(console, value24 + " " + std::to_string(value25) + " " + std::to_string(value26) + " " + std::to_string(temper_std::compareUnsigned(int64_t{-2}, int64_t{-2})));
    int64_t tenth = temper_std::divUnsigned(int64_t{-1}, int64_t{10});
    int64_t lastDigit = temper_std::remUnsigned(int64_t{-1}, int64_t{10});
    int64_t byHuge = temper_std::divUnsigned(int64_t{-1}, int64_t{-2});
    int64_t smallByHuge = temper_std::divUnsigned(int64_t{5}, int64_t{-2});
    core::Console::log(console, std::to_string(tenth) + " " + std::to_string(lastDigit) + " " + std::to_string(byHuge) + " " + std::to_string(smallByHuge));
    std::shared_ptr<std::vector<int32_t>> edges = core::List::make<int32_t>(0, 1, 2, 9, 10, 65535, 65536, 2147483646, 2147483647, INT32_MIN, -2147483647, -10, -2, -1);
    int32_t pairs = 0;
    int32_t wrong = 0;
    int32_t length4 = core::List::length<int32_t>(edges);
    int32_t i6 = 0;
    while (i6 < length4) {
      int32_t a = core::List::get<int32_t>(edges, i6);
      i6 = core::Int::add(i6, 1);
      int32_t length5 = core::List::length<int32_t>(edges);
      int32_t i7 = 0;
      while (i7 < length5) {
        int32_t b = core::List::get<int32_t>(edges, i7);
        i7 = core::Int::add(i7, 1);
        int64_t wideA = temper_std::toUnsigned64(a);
        int64_t wideB = temper_std::toUnsigned64(b);
        int32_t order = wideA < wideB ? -1 : wideA > wideB ? 1 : 0;
        if (temper_std::compareUnsigned32(a, b) != order) {
          wrong = core::Int::add(wrong, 1);
        }
        if (b != 0) {
          int32_t quotient = temper_std::divUnsigned32(a, b);
          int32_t rest = temper_std::remUnsigned32(a, b);
          int64_t unsigned64 = temper_std::toUnsigned64(quotient);
          if (unsigned64 != core::Int64::div_wrap(wideA, wideB)) {
            wrong = core::Int::add(wrong, 1);
          }
          int64_t value27 = temper_std::toUnsigned64(rest);
          if (value27 != core::Int64::mod_wrap(wideA, wideB)) {
            wrong = core::Int::add(wrong, 1);
          }
        }
        pairs = core::Int::add(pairs, 1);
      }
    }
    core::Console::log(console, std::to_string(pairs) + " pairs, " + std::to_string(wrong) + " wrong");
    core::Str shown = core::List::join(edges, TEMPER_STR(" "), [](int32_t n) -> core::Str { return temper_std::toUnsignedString32(n); });
    core::Console::log(console, shown);
    int32_t value28 = temper_std::divUnsigned32(-1, 10);
    int32_t value29 = temper_std::remUnsigned32(-1, 10);
    int32_t value30 = temper_std::divUnsigned32(-1, -2);
    int32_t value31 = temper_std::divUnsigned32(5, -2);
    core::Console::log(console, std::to_string(value28) + " " + std::to_string(value29) + " " + std::to_string(value30) + " " + std::to_string(value31) + " " + std::to_string(temper_std::toUnsigned64(INT32_MIN)));
  });
}

}  // namespace binary_std_core_bodies
