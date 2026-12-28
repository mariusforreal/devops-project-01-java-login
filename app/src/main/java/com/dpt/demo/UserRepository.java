package com.dpt.demo;

import java.util.Optional;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

/** All SQL uses bound parameters, so user input is never concatenated into a query. */
@Repository
public class UserRepository {

	private final JdbcTemplate jdbc;

	public UserRepository(JdbcTemplate jdbc) {
		this.jdbc = jdbc;
	}

	/**
	 * @throws org.springframework.dao.DuplicateKeyException if the username or email already exists
	 */
	public void create(String firstName, String lastName, String email, String username, String passwordHash) {
		jdbc.update(
				"INSERT INTO Employee (first_name, last_name, email, username, password, regdate) "
						+ "VALUES (?, ?, ?, ?, ?, CURRENT_DATE)",
				firstName, lastName, email, username, passwordHash);
	}

	public Optional<Employee> findByUsername(String username) {
		return jdbc.query(
				"SELECT first_name, username, password, regdate FROM Employee WHERE username = ?",
				(rs, rowNum) -> new Employee(rs.getString("first_name"), rs.getString("username"),
						rs.getString("password"), rs.getDate("regdate").toLocalDate()),
				username).stream().findFirst();
	}

}
