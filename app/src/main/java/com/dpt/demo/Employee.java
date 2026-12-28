package com.dpt.demo;

import java.time.LocalDate;

/** Minimal projection of the Employee table needed for authentication and the welcome page. */
public record Employee(String firstName, String username, String passwordHash, LocalDate registered) {
}
