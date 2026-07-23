R := https://github.com/makeplus/makes
M := .cache/makes
$(shell [ -d '$M' ] || git clone -q $R '$M')

RCD-URL := https://github.com/acmeism/RosettaCodeData

include $M/init.mk
include $M/ys.mk
include $M/babashka.mk
include $M/glojure.mk
include $M/jolt.mk
include $M/gloat.mk
include $M/clean.mk

MAKES-CLEAN := $(wildcard $(filter-out \
  rcd/ glo/ glop/ lgvm/ lglvm/, \
  $(shell cat .gitignore)))
MAKES-REALCLEAN := glo glop lgvm lglvm
MAKES-DISTCLEAN += rcd

RUN-OPTS := $(strip \
  $(foreach name,bb glj jolt glo glop lgvm lglvm,$(if $(filter 1,$($(name))),--$(name))) \
  $(foreach name,count timeout head,$(if $($(name)),--$(name)=$($(name)))) \
  $(if $(rcd),"--rcd=$(rcd)") \
  $(if $(file),"--file=$(file)") \
  $(if $(filter 1,$(show)),--show) \
  $(if $(filter 1,$(hide)),--hide) \
  $(if $(filter 1,$(shuffle)),--shuffle))

default:: deps

.PHONY: deps deps-env run tools
deps: rcd tools

tools: $(YS) $(BB) $(GLJ) $(JOLT) $(GLOAT)

run: deps
	@./ys-test-rcd $(RUN-OPTS)

deps-env:
	@printf 'ys=%q\nbb=%q\nglj=%q\njolt=%q\ngloat=%q\n' \
	  '$(YS)' '$(BB)' '$(GLJ)' '$(JOLT)' '$(GLOAT)'

rcd:
	git clone -q --depth=1 $(RCD-URL) $@

include $M/shell.mk
