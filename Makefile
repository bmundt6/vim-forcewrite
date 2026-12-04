.PHONY: test help

help:
	@echo "Available targets:"
	@echo "  test    Run vim-forcewrite automated test suite"

test:
	vim -i NONE -u NONE -N -e -s -S test/run_tests.vim
	@echo "All vim-forcewrite tests passed successfully!"
