package com.micropay.usuarios.web;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.micropay.usuarios.service.UserService;
import com.micropay.usuarios.web.dto.CreateUserRequest;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.WebMvcTest;
import org.springframework.boot.test.mock.mockito.MockBean;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;

import java.util.Optional;
import java.util.UUID;

import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@WebMvcTest(UserController.class)
class UserControllerTest {
    private static final String EMAIL = "a@b.com";

    @Autowired
    MockMvc mvc;

    @Autowired
    ObjectMapper mapper;

    @MockBean
    UserService service;

    @Test
    void obtieneUsuarioPorId() throws Exception {
        UUID id = UUID.randomUUID();
    when(service.findById(id)).thenReturn(Optional.of(new com.micropay.usuarios.domain.User(id, "Ana", EMAIL)));

        mvc.perform(get("/usuarios/" + id))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.name").value("Ana"));
    }

    @Test
    void creaUsuarioValido() throws Exception {
    String json = mapper.writeValueAsString(new CreateUserRequest("Ana", EMAIL));
    when(service.create("Ana", EMAIL)).thenAnswer(inv -> new com.micropay.usuarios.domain.User(UUID.randomUUID(), "Ana", EMAIL));

        mvc.perform(post("/usuarios").contentType(MediaType.APPLICATION_JSON).content(json))
                .andExpect(status().isCreated())
                .andExpect(header().exists("Location"));
    }

    @Test
    void validaEmailInvalido() throws Exception {
    String json = mapper.writeValueAsString(new CreateUserRequest("Ana", "invalido"));
        mvc.perform(post("/usuarios").contentType(MediaType.APPLICATION_JSON).content(json))
                .andExpect(status().isUnprocessableEntity());
    }
}
