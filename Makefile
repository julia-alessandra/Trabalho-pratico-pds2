OS_NAME := $(shell uname -s)
EXECUTABLE_EXT :=
RM_CMD := rm -f
RMDIR_CMD := rm -rf

LINK_MSG := 🛠️ Linking $(EXECUTABLE)...
COMPILE_MSG := ⚙️ Compiling $<...
CLEAN_BUILD_MSG := 🧹 Cleaning up build files and target...
CLEAN_DOCS_MSG := 🧹 Cleaning up documentation files...
DOXYGEN_CONFIG_MSG := 📄 Generating documentation...
CLEAN_BUILD_SUCCESS_MSG := ✅ Build clean finished.
CLEAN_DOCS_SUCCESS_MSG := ✅ Docs clean finished.

CXX := g++
CXXFLAGS := -std=c++17 -Wall -Wextra -pedantic -Wno-unused-parameter -Iinclude -MMD -MP
LDFLAGS :=

BUILD_DIR := build
SRC_DIR := src
INCLUDE_DIR := include
TARGET := programa
EXECUTABLE := $(TARGET)$(EXECUTABLE_EXT)

DOC_DIR := docs
DOXYGEN_CMD := doxygen Doxyfile
DOXYGEN_GENERATED_DIRS := $(DOC_DIR)/html

SOURCES := $(wildcard $(SRC_DIR)/*.cpp) $(wildcard $(SRC_DIR)/*/*.cpp)
OBJECTS := $(patsubst $(SRC_DIR)/%.cpp, $(BUILD_DIR)/%.o, $(SOURCES))
DEPS := $(patsubst $(SRC_DIR)/%.cpp, $(BUILD_DIR)/%.d, $(SOURCES))

.PHONY: all clean clean_build clean_docs rebuild doc redoc

all: $(EXECUTABLE)

$(EXECUTABLE): $(OBJECTS)
	@echo "$(LINK_MSG)"
	$(CXX) $(OBJECTS) $(LDFLAGS) -o $@

$(BUILD_DIR)/%.o: $(SRC_DIR)/%.cpp
	@mkdir -p $(dir $@)
	@echo "$(COMPILE_MSG)"
	$(CXX) $(CXXFLAGS) -c $< -o $@

rebuild: clean_build all

doc:
	@echo "$(DOXYGEN_CONFIG_MSG)"
	@mkdir -p $(DOC_DIR)
	@$(DOXYGEN_CMD)

redoc: clean_docs doc

clean_build:
	@echo "$(CLEAN_BUILD_MSG)"
	-@$(RMDIR_CMD) $(BUILD_DIR) 2>/dev/null || true
	-@$(RM_CMD) $(EXECUTABLE) 2>/dev/null || true
	@echo "$(CLEAN_BUILD_SUCCESS_MSG)"

clean_docs:
	@echo "$(CLEAN_DOCS_MSG)"
	-@$(RMDIR_CMD) $(DOXYGEN_GENERATED_DIRS) 2>/dev/null || true
	@echo "$(CLEAN_DOCS_SUCCESS_MSG)"

clean: clean_build clean_docs

-include $(DEPS)
