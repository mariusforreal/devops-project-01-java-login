package com.dpt.demo;

import javax.validation.Valid;

import org.springframework.dao.DuplicateKeyException;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Controller;
import org.springframework.validation.BindingResult;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.servlet.ModelAndView;

@Controller
public class RegisterController {

	private final UserRepository users;
	private final PasswordEncoder passwordEncoder;

	public RegisterController(UserRepository users, PasswordEncoder passwordEncoder) {
		this.users = users;
		this.passwordEncoder = passwordEncoder;
	}

	@GetMapping("/register")
	public ModelAndView registerForm() {
		return new ModelAndView("register");
	}

	@PostMapping("/register")
	public ModelAndView register(@Valid @ModelAttribute("form") RegistrationForm form, BindingResult result) {
		ModelAndView mv = new ModelAndView("register");

		if (result.hasErrors()) {
			mv.addObject("errors", result.getAllErrors().stream().map(e -> e.getDefaultMessage()).toList());
			mv.setStatus(HttpStatus.BAD_REQUEST);
			return mv;
		}

		try {
			users.create(form.getFirstName(), form.getLastName(), form.getEmail(), form.getUserName(),
					passwordEncoder.encode(form.getPassword()));
		} catch (DuplicateKeyException ex) {
			mv.addObject("errors", java.util.List.of("That user name or email is already registered"));
			mv.setStatus(HttpStatus.CONFLICT);
			return mv;
		}

		// Show an empty form together with the confirmation.
		mv.addObject("form", new RegistrationForm());
		mv.addObject("message", "user account has been added for " + form.getUserName());
		return mv;
	}

}
