package com.dpt.demo;

import javax.servlet.RequestDispatcher;
import javax.servlet.http.HttpServletRequest;

import org.springframework.boot.web.servlet.error.ErrorController;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.servlet.ModelAndView;

/** Renders the friendly error page for any failure (404, 403, 500, ...). No stack traces reach the browser. */
@Controller
public class ErrorPageController implements ErrorController {

	@RequestMapping("/error")
	public ModelAndView error(HttpServletRequest request) {
		Object status = request.getAttribute(RequestDispatcher.ERROR_STATUS_CODE);
		int code = status instanceof Integer ? (Integer) status : 500;

		ModelAndView mv = new ModelAndView("error");
		mv.addObject("status", code);
		mv.setStatus(org.springframework.http.HttpStatus.resolve(code) != null
				? org.springframework.http.HttpStatus.resolve(code)
				: org.springframework.http.HttpStatus.INTERNAL_SERVER_ERROR);
		return mv;
	}

}
