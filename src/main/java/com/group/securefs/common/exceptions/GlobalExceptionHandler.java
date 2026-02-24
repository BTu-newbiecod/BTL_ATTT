package com.group.securefs.common.exceptions;

import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.ControllerAdvice;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.servlet.NoHandlerFoundException;

@ControllerAdvice
public class GlobalExceptionHandler {

  @ExceptionHandler(NoHandlerFoundException.class)
  public String handleNotFoundError(NoHandlerFoundException ex, Model model) {
    model.addAttribute("errorCode", "404");
    model.addAttribute("errorMessage", "The page or file does not exist");
    return "error-page";
  }

  @ExceptionHandler(Exception.class)
  public String handleGeneralError(Exception ex, Model model) {
    model.addAttribute("errorCode", "500");
    model.addAttribute("errorMessage", "An error occurred");
    return "error-page";
  }
}