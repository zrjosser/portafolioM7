package com.micropay.usuarios.domain;

import java.util.Objects;
import java.util.UUID;

public class User {
    private final UUID id;
    private String name;
    private String email;

    public User(UUID id, String name, String email) {
        this.id = Objects.requireNonNull(id, "id requerido");
        setName(name);
        setEmail(email);
    }

    public UUID getId() { return id; }
    public String getName() { return name; }
    public String getEmail() { return email; }

    public void setName(String name) {
        if (name == null || name.isBlank()) {
            throw new IllegalArgumentException("nombre requerido");
        }
        this.name = name.trim();
    }

    public void setEmail(String email) {
        if (email == null || !email.contains("@")) {
            throw new IllegalArgumentException("email inválido");
        }
        this.email = email.toLowerCase();
    }
}
