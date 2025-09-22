package com.micropay.usuarios.service;

import com.micropay.usuarios.domain.User;
import com.micropay.usuarios.repository.UserRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;
import org.mockito.Mockito;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

class UserServiceTest {
    private UserRepository repo;
    private UserService service;

    @BeforeEach
    void setup() {
        repo = mock(UserRepository.class);
        service = new UserService(repo);
    }

    @Test
    void creaUsuarioExitosamente() {
        when(repo.existsByEmail("a@b.com")).thenReturn(false);
        ArgumentCaptor<User> captor = ArgumentCaptor.forClass(User.class);

        User created = service.create("Ana", "a@b.com");

        verify(repo).save(captor.capture());
        assertEquals(created.getId(), captor.getValue().getId());
        assertEquals("ana@b.com", created.getEmail());
    }

    @Test
    void noPermiteEmailDuplicadoAlCrear() {
        when(repo.existsByEmail("a@b.com")).thenReturn(true);
        assertThrows(IllegalArgumentException.class, () -> service.create("Ana", "a@b.com"));
    }

    @Test
    void actualizaUsuarioExitosamente() {
        UUID id = UUID.randomUUID();
        User existing = new User(id, "Ana", "a@b.com");
        when(repo.findById(id)).thenReturn(Optional.of(existing));
        when(repo.existsByEmail("c@d.com")).thenReturn(false);
        when(repo.save(any())).thenAnswer(inv -> inv.getArgument(0));

        User updated = service.update(id, "Ana María", "c@d.com");

        assertEquals("Ana María", updated.getName());
        assertEquals("c@d.com", updated.getEmail());
    }

    @Test
    void noActualizaSiNoExiste() {
        UUID id = UUID.randomUUID();
        when(repo.findById(id)).thenReturn(Optional.empty());
        assertThrows(IllegalArgumentException.class, () -> service.update(id, "Ana", "a@b.com"));
    }

    @Test
    void noActualizaAEmailDuplicado() {
        UUID id = UUID.randomUUID();
        User existing = new User(id, "Ana", "a@b.com");
        when(repo.findById(id)).thenReturn(Optional.of(existing));
        when(repo.existsByEmail("dup@b.com")).thenReturn(true);
        assertThrows(IllegalArgumentException.class, () -> service.update(id, "Ana", "dup@b.com"));
    }

    @Test
    void listaUsuarios() {
        when(repo.findAll()).thenReturn(List.of(new User(UUID.randomUUID(), "A", "a@b.com")));
        assertEquals(1, service.findAll().size());
    }

    @Test
    void buscaPorId() {
        UUID id = UUID.randomUUID();
        when(repo.findById(id)).thenReturn(Optional.of(new User(id, "A", "a@b.com")));
        assertTrue(service.findById(id).isPresent());
    }

    @Test
    void eliminaUsuario() {
        UUID id = UUID.randomUUID();
        service.delete(id);
        verify(repo).deleteById(id);
    }
}
