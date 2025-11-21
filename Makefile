ifdef ComSpec
  WINDOWS_CMD := 1
endif

ifdef windir
  WINDOWS_CMD := 1
endif

UNAME_S := $(shell uname 2>/dev/null)
ifneq ($(UNAME_S),)
  WINDOWS_CMD :=
endif

ifeq ($(WINDOWS_CMD),1)
    OS_NAME := Windows
    EXECUTABLE_EXT := .exe
    RM := del /Q
    RMDIR := rmdir /S /Q
    MKDIR = if not exist $(subst /,\,,$(1)) mkdir $(subst /,\,,$(1))
    ECHO_LINK = Linking $(EXECUTABLE)...
    ECHO_COMPILE = Compiling $<...
    ECHO_CLEAN = Cleaning up build directory...
    ECHO_CLEAN_OK = Clean finished.
    ECHO_DOC = Generating documentation...
else
    OS_NAME := Unix
    EXECUTABLE_EXT :=
    RM := rm -f
    RMDIR := rm -rf
    MKDIR = mkdir -p $(1)
    ECHO_LINK = 🛠️ Linking $(EXECUTABLE)...
    ECHO_COMPILE = ⚙️ Compiling $<...
    ECHO_CLEAN = 🧹 Cleaning build directory...
    ECHO_CLEAN_OK = ✅ Clean finished.
    ECHO_DOC = 📄 Generating documentation...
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
	@echo "$(ECHO_LINK)"
	$(CXX) $(OBJECTS) $(LDFLAGS) -o $@

$(BUILD_DIR)/%.o: $(SRC_DIR)/%.cpp
	@$(call MKDIR,$(dir $@))
	@echo "$(ECHO_COMPILE)"
	$(CXX) $(CXXFLAGS) -c $< -o $@

doc:
	@echo "$(ECHO_DOC)"
	@$(call MKDIR,$(DOC_DIR))
	@$(DOXYGEN_CMD)

clean:
	@echo "$(ECHO_CLEAN)"
	-@$(RMDIR) $(BUILD_DIR) 2>NUL 2>/dev/null || true
	-@$(RM) $(EXECUTABLE) 2>NUL 2>/dev/null || true
	-@$(RMDIR) $(DOC_DIR) 2>NUL 2>/dev/null || true
	@echo "$(ECHO_CLEAN_OK)"

rebuild: clean all

-include $(DEPS)
