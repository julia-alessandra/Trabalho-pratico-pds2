#ifndef MOCK_HPP
#define MOCK_HPP

#include <string>
#include <vector>

bool insert(std::string filename, std::string data);

std::string find(std::string filename, long id);

std::vector<std::string> findAll(std::string filename);

std::string update(std::string filename, long id, std::string data);

bool remove(std::string filename, long id);

#endif