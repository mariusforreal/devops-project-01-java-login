package com.dpt.demo;

import java.util.Optional;

import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.ModelAndView;

@Controller
public class LoginController {

	private final UserRepository users;
	private final PasswordEncoder passwordEncoder;

	public LoginController(UserRepository users, PasswordEncoder passwordEncoder) {
		this.users = users;
		this.passwordEncoder = passwordEncoder;
	}

	@GetMapping("/login")
	public ModelAndView loginForm() {
		return new ModelAndView("login");
	}

	@PostMapping("/login")
	public ModelAndView login(@RequestParam("userName") String userName, @RequestParam("password") String password) {
		Optional<Employee> employee = users.findByUsername(userName);

		if (employee.isPresent() && passwordEncoder.matches(password, employee.get().passwordHash())) {
			ModelAndView mv = new ModelAndView("user");
			mv.addObject("username", employee.get().firstName());
			mv.addObject("memberSince", employee.get().registered());
			mv.addObject("loggedIn", true);
			return mv;
		}

		ModelAndView mv = new ModelAndView("login");
		mv.addObject("errorMessage", "Invalid username or password");
		mv.addObject("userName", userName);
		mv.setStatus(HttpStatus.UNAUTHORIZED);
		return mv;
	}

}
