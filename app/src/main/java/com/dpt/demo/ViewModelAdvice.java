package com.dpt.demo;

import org.springframework.web.bind.annotation.ControllerAdvice;
import org.springframework.web.bind.annotation.ModelAttribute;

/** Makes the serving instance available to every view (footer, home page, dashboard). */
@ControllerAdvice
public class ViewModelAdvice {

	private final InstanceInfo instance;

	public ViewModelAdvice(InstanceInfo instance) {
		this.instance = instance;
	}

	@ModelAttribute("instance")
	public InstanceInfo instance() {
		return instance;
	}

}
