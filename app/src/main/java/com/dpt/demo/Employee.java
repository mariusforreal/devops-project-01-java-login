package com.dpt.demo;

/** Minimal projection of the Employee table needed for authentication. */
public record Employee(String firstName, String username, String passwordHash) {
}
