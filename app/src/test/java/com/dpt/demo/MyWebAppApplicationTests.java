package com.dpt.demo;

import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.csrf;
import static org.hamcrest.Matchers.containsString;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.forwardedUrl;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.model;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.web.servlet.MockMvc;

@SpringBootTest
@AutoConfigureMockMvc
class MyWebAppApplicationTests {

	@Autowired
	private MockMvc mvc;

	@Test
	void contextLoads() {
	}

	@Test
	void homePageRenders() throws Exception {
		mvc.perform(get("/")).andExpect(status().isOk()).andExpect(forwardedUrl("/WEB-INF/pages/home.jsp"));
	}

	@Test
	void loginAndRegisterPagesRender() throws Exception {
		mvc.perform(get("/login")).andExpect(status().isOk()).andExpect(forwardedUrl("/WEB-INF/pages/login.jsp"));
		mvc.perform(get("/register")).andExpect(status().isOk()).andExpect(forwardedUrl("/WEB-INF/pages/register.jsp"));
	}

	@Test
	void contentSecurityPolicyIsSent() throws Exception {
		mvc.perform(get("/")).andExpect(header().string("Content-Security-Policy", containsString("default-src 'self'")))
				.andExpect(header().string("Content-Security-Policy", containsString("frame-ancestors 'none'")));
	}

	@Test
	void unknownPageShowsFriendlyErrorPage() throws Exception {
		mvc.perform(get("/does-not-exist")).andExpect(status().isNotFound());
	}

	@Test
	void registerRejectsRequestWithoutCsrfToken() throws Exception {
		mvc.perform(post("/register").param("userName", "x")).andExpect(status().isForbidden());
	}

	@Test
	void registerThenLoginSucceeds() throws Exception {
		mvc.perform(post("/register").with(csrf())
				.param("firstName", "Ada").param("lastName", "Lovelace")
				.param("email", "ada@example.com").param("userName", "ada")
				.param("password", "correct-horse"))
				.andExpect(status().isOk())
				.andExpect(model().attribute("message", "user account has been added for ada"));

		mvc.perform(post("/login").with(csrf()).param("userName", "ada").param("password", "correct-horse"))
				.andExpect(status().isOk())
				.andExpect(forwardedUrl("/WEB-INF/pages/user.jsp"))
				.andExpect(model().attribute("username", "Ada"))
				.andExpect(model().attributeExists("memberSince"));
	}

	@Test
	void duplicateRegistrationIsRejected() throws Exception {
		for (int i = 0; i < 2; i++) {
			mvc.perform(post("/register").with(csrf())
					.param("firstName", "Bob").param("lastName", "Builder")
					.param("email", "bob@example.com").param("userName", "bob")
					.param("password", "correct-horse"))
					.andExpect(status().is(i == 0 ? 200 : 409));
		}
	}

	@Test
	void weakPasswordIsRejected() throws Exception {
		mvc.perform(post("/register").with(csrf())
				.param("firstName", "Eve").param("lastName", "E")
				.param("email", "eve@example.com").param("userName", "eve")
				.param("password", "short"))
				.andExpect(status().isBadRequest());
	}

	@Test
	void wrongPasswordIsRejected() throws Exception {
		mvc.perform(post("/register").with(csrf())
				.param("firstName", "Cy").param("lastName", "C")
				.param("email", "cy@example.com").param("userName", "cy")
				.param("password", "correct-horse"))
				.andExpect(status().isOk());

		mvc.perform(post("/login").with(csrf()).param("userName", "cy").param("password", "wrong-password"))
				.andExpect(status().isUnauthorized())
				.andExpect(forwardedUrl("/WEB-INF/pages/login.jsp"));
	}

	@Test
	void sqlInjectionAttemptDoesNotLogIn() throws Exception {
		mvc.perform(post("/login").with(csrf()).param("userName", "' OR '1'='1").param("password", "' OR '1'='1"))
				.andExpect(status().isUnauthorized());
	}

}
