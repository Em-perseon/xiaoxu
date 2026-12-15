# Find all .typ files in content/ that don't start with an underscore in their path
TYPST ?= typst
PREVIEW_PORT ?= 8080
TYP_FILES := $(shell find content -name '*.typ' -not -path '*/_*')

# Generate corresponding HTML file paths in _site/
HTML_FILES := $(patsubst content/%.typ,_site/%.html,$(TYP_FILES))

# The main target 'html' depends on all generated HTML files and assets
html: $(HTML_FILES) assets

# Shared episode layout and each category's catalogue feed its detail pages.
$(filter _site/blog/backlog/series/%,$(HTML_FILES)): content/blog/backlog/_screen.typ content/blog/backlog/series/index.typ
$(filter _site/blog/backlog/anime/%,$(HTML_FILES)): content/blog/backlog/_screen.typ content/blog/backlog/anime/index.typ

# Pattern rule to compile .typ files to .html files
# $< is the first prerequisite (the .typ file)
# $@ is the target (the .html file)
# $(@D) is the directory part of the target
_site/%.html: content/%.typ config.typ content/_components.typ
	@mkdir -p $(@D)
	$(TYPST) compile --root .. --features html --format html $< $@

assets:
	@mkdir -p _site/assets
	@cp -r assets/* _site/assets/

# Watch, rebuild, serve, and live-reload with the GitHub Pages path prefix.
preview:
	python3 scripts/dev_server.py --port $(PREVIEW_PORT)

# A clean rule to remove generated files
clean:
	rm -rf _site/*

.PHONY: html preview clean assets
