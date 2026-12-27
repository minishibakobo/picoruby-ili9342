# picoruby-ili9342

PicoRuby mrbgem for the ILI9342C panel, laid out like the gems of upstream `picoruby/picoruby`.

## Split between Ruby and C

- Ruby (`mrblib`): init sequence, rotation, backlight, `draw_rect` / `draw_ellipse`
  wrappers, text blitting.
- C (`src/mruby/ili9342.c`): `fill_rect`, `draw_pixel`, `draw_line`, `_draw_ellipse`.
  Each issues CASET/RASET, RAMWR, and the pixel stream itself, so a shape is one
  Ruby call. Pixels go out as Strings of up to 2 KB per `SPI#write`.
- The bus is reached only through the injected `@spi` / `@dc` / `@cs` objects
  (`SPI#write`, `GPIO#write`), from C via `mrb_funcall_id`. That is what lets the
  host tests run against Ruby fakes, so do not call the SPI/GPIO C API directly.
- CS must stay low across RAMWR and the whole pixel payload.

## CoreS3 rst_pin / bl_pin

LCD reset is on the AW9523 IO expander (I2C 0x58, P1.1) and the backlight rail is
AXP2101 (I2C 0x34) DLDO1. Pass a dummy unwired GPIO for `rst_pin:` / `bl_pin:` and
drive reset and backlight through those chips from the caller.

## コメント

コメントを書かない。コードは How、テストは What (テスト名)、コミットログは Why を担う。残すのは toolchain が読むもの (magic comment、型注釈、rigor/steep 指示) だけ。

## PicoRuby compatibility (mrblib)

Avoid `defined?` (use `Object.const_defined?`), `Hash#fetch`, `String#reverse`,
`String#rjust`, inline `rescue`, `proc` / `lambda`. Prefer `while` loops.

## Tests

```
picorake test                  # builds the VM of build_config/host.rb when needed, then picotest. rake test does the same
picorake FILTER=<file> test
```

- The PicoRuby version is only in `pico.yml` and `pico.lock`.
- FakeSPI records `command_bytes` (writes while DC is low) apart from raw `writes`. Keep the fakes free of
  CRuby-only Array methods (`count`, `flat_map`, enumerators), because they run on the PicoRuby VM.
- Boards have a 32-bit `mrb_int` and the test VM a 64-bit one, so compute products of coordinates in `int64_t`.

## Git

Conventional Commits (`feat` / `fix` / `docs` / `test` / `refactor` / `chore`),
imperative mood, English.
