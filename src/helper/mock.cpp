#include "helper/mock.hpp"

#include <algorithm>
#include <fstream>
#include <iostream>
#include <limits>
#include <sstream>
#include <stdexcept>
#include <vector>

std::vector<std::string> readAllLines(const std::string& filename) {
    std::vector<std::string> lines;
    std::ifstream file(filename);

    if (!file.is_open()) {
        return lines;
    }

    std::string line;
    while (std::getline(file, line)) {
        if (!line.empty()) {
            lines.push_back(line);
        }
    }

    return lines;
}

void writeAllLines(const std::string& filename,
                   const std::vector<std::string>& lines) {
    std::ofstream file(filename, std::ios::trunc);

    if (!file.is_open()) {
        std::cerr << "Error: Could not open file for writing: " << filename
                  << std::endl;
        return;
    }
    for (const std::string& line : lines) {
        file << line << "\n";
    }
}

long extractIdFromLine(const std::string& line) {
    size_t comma_pos = line.find(',');
    std::string id_str;

    if (comma_pos != std::string::npos) {
        id_str = line.substr(0, comma_pos);
    } else {
        id_str = line;
    }

    try {
        return std::stol(id_str);
    } catch (const std::exception& e) {
        return -1;
    }
}

bool insert(std::string filename, std::string data) {
    std::vector<std::string> lines = readAllLines(filename);
    long max_id = 0;

    size_t data_start_index = 0;
    if (!lines.empty() && extractIdFromLine(lines[0]) == -1) {
        data_start_index = 1;
    }

    for (size_t i = data_start_index; i < lines.size(); ++i) {
        long current_id = extractIdFromLine(lines[i]);
        if (current_id > max_id) {
            max_id = current_id;
        }
    }

    long new_id = max_id + 1;
    std::string new_record;

    if (data.empty()) {
        new_record = std::to_string(new_id);
    } else {
        new_record = std::to_string(new_id) + "," + data;
    }

    std::ofstream file(filename, std::ios::app);
    if (!file.is_open()) {
        std::cerr << "Error: Could not open file for appending: " << filename
                  << std::endl;
        return false;
    }
    file << new_record << "\n";

    return true;
}

std::string find(std::string filename, long id) {
    std::vector<std::string> lines = readAllLines(filename);
    std::string id_str = std::to_string(id);

    size_t data_start_index = 0;
    if (!lines.empty() && extractIdFromLine(lines[0]) == -1) {
        data_start_index = 1;
    }

    for (size_t i = data_start_index; i < lines.size(); ++i) {
        const std::string& line = lines[i];
        long current_id = extractIdFromLine(line);

        if (current_id == id) {
            return line;
        }
    }
    return "";
}

std::vector<std::string> findAll(std::string filename) {
    std::vector<std::string> all_lines = readAllLines(filename);
    if (all_lines.empty()) {
        return {};
    }

    size_t data_start_index = 0;
    if (extractIdFromLine(all_lines[0]) == -1) {
        data_start_index = 1;
    }

    if (all_lines.size() > data_start_index) {
        return std::vector<std::string>(all_lines.begin() + data_start_index,
                                        all_lines.end());
    }
    return {};
}

std::string update(std::string filename, long id, std::string data) {
    std::vector<std::string> lines = readAllLines(filename);
    std::string id_str = std::to_string(id);
    std::string new_record;
    bool updated = false;

    if (data.empty()) {
        new_record = id_str;
    } else {
        new_record = id_str + "," + data;
    }

    size_t data_start_index = 0;
    if (!lines.empty() && extractIdFromLine(lines[0]) == -1) {
        data_start_index = 1;
    }

    for (size_t i = data_start_index; i < lines.size(); ++i) {
        std::string& line = lines[i];
        long current_id = extractIdFromLine(line);

        if (current_id == id) {
            line = new_record;
            updated = true;
            break;
        }
    }

    if (updated) {
        writeAllLines(filename, lines);
        return new_record;
    }

    return "";
}

bool remove(std::string filename, long id) {
    std::vector<std::string> lines = readAllLines(filename);
    size_t initial_size = lines.size();

    auto start_it = lines.begin();
    if (!lines.empty() && extractIdFromLine(lines[0]) == -1) {
        start_it++;
    }

    lines.erase(std::remove_if(start_it, lines.end(),
                               [&id](const std::string& line) {
                                   return extractIdFromLine(line) == id;
                               }),
                lines.end());

    if (lines.size() < initial_size) {
        writeAllLines(filename, lines);
        return true;
    }

    return false;
}