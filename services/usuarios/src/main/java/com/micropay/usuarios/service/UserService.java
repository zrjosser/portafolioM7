package com.micropay.usuarios.service;

import com.micropay.usuarios.domain.User;
import com.micropay.usuarios.repository.UserRepository;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

public class UserService {
    private final UserRepository repo;

    public UserService(UserRepository repo) {
        this.repo = repo;
    }

    public User create(String name, String email) {
        if (repo.existsByEmail(email)) {
            throw new IllegalArgumentException("email duplicado");
        }
        User u = new User(UUID.randomUUID(), name, email);
        return repo.save(u);
    }

    public Optional<User> findById(UUID id) { return repo.findById(id); }

    public List<User> findAll() { return repo.findAll(); }

    public User update(UUID id, String name, String email) {
        User existing = repo.findById(id).orElseThrow(() -> new IllegalArgumentException("usuario no encontrado"));
        if (!existing.getEmail().equalsIgnoreCase(email) && repo.existsByEmail(email)) {
            throw new IllegalArgumentException("email duplicado");
        }
        existing.setName(name);
        existing.setEmail(email);
        return repo.save(existing);
    }

    public void delete(UUID id) { repo.deleteById(id); }
}
