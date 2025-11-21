ifeq ($(OS),Windows_NT)
    OS_NAME := Windows
    EXECUTABLE_EXT := .exe
    LINK_MSG := Linking $(EXECUTABLE)...
    COMPILE_MSG := Compiling $<...
    CLEAN_MSG := Cleaning up build directory and target...
    CLEAN_SUCCESS_MSG := Clean finished.
    DOXYGEN_CONFIG_MSG := Generating documentation...
else
    OS_NAME := $(shell uname -s)
    EXECUTABLE_EXT :=
    LINK_MSG := 🛠️ Linking $(EXECUTABLE)...
    COMPILE_MSG := ⚙️ Compiling $<...
    CLEAN_MSG := 🧹 Cleaning up build directory and target...
    CLEAN_SUCCESS_MSG := ✅ Clean finished.
    DOXYGEN_CONFIG_MSG := 📄 Generating documentation...
endif

RM_CMD := rm -f
RMDIR_CMD := rm -rf
MKDIR_CMD := mkdir -p

CXX := g++
CXXFLAGS := -std=c++17 -Wall -Wextra -pedantic -Wno-unused-parameter -Iinclude -MMD -MP
LDFLAGS :=

BUILD_DIR := build
SRC_DIR := src
INCLUDE_DIR := include
TARGET := programa
EXECUTABLE := $(TARGET)$(EXECUTABLE_EXT)

DOC_DIR := docs/html_doc
DOXYGEN_CMD := doxygen Doxyfile

SOURCES := $(wildcard $(SRC_DIR)/*.cpp) $(wildcard $(SRC_DIR)/*/*.cpp)
OBJECTS := $(patsubst $(SRC_DIR)/%.cpp, $(BUILD_DIR)/%.o, $(SOURCES))
DEPS := $(patsubst $(SRC_DIR)/%.cpp, $(BUILD_DIR)/%.d, $(SOURCES))

.PHONY: all clean rebuild doc

all: $(EXECUTABLE)

$(EXECUTABLE): $(OBJECTS)
	@echo "$(LINK_MSG)"
	$(CXX) $(OBJECTS) $(LDFLAGS) -o $@

$(BUILD_DIR)/%.o: $(SRC_DIR)/%.cpp
	@$(MKDIR_CMD) $(dir $@)
	@echo "$(COMPILE_MSG)"
	$(CXX) $(CXXFLAGS) -c $< -o $@

doc:
	@echo "$(DOXYGEN_CONFIG_MSG)"
	@$(MKDIR_CMD) $(DOC_DIR)
	@$(DOXYGEN_CMD)

clean:
	@echo "$(CLEAN_MSG)"
	-@$(RMDIR_CMD) $(BUILD_DIR)
	-@$(RM_CMD) $(EXECUTABLE)
	-@$(RMDIR_CMD) $(DOC_DIR)
	@echo "$(CLEAN_SUCCESS_MSG)"

rebuild: clean all

-include $(DEPS)
