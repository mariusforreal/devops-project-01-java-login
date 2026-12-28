<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Sign up"/>
<%@ include file="/WEB-INF/fragments/header.jspf" %>

<div class="auth">
  <div class="card auth-card">
    <h1>Create your account</h1>
    <p class="sub">It takes a few seconds. Your password is stored as a BCrypt hash.</p>

    <c:if test="${not empty message}">
      <div class="alert alert-success" role="status">
        <c:out value="${message}"/>. <a href="${pageContext.request.contextPath}/login">Log in now</a>
      </div>
    </c:if>
    <c:if test="${not empty errors}">
      <div class="alert alert-error" role="alert">
        <ul><c:forEach var="e" items="${errors}"><li><c:out value="${e}"/></li></c:forEach></ul>
      </div>
    </c:if>

    <form method="post" action="${pageContext.request.contextPath}/register">
      <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
      <div class="row">
        <div class="field">
          <label for="firstName">First name</label>
          <input type="text" id="firstName" name="firstName" value="<c:out value='${form.firstName}'/>" autocomplete="given-name" required>
        </div>
        <div class="field">
          <label for="lastName">Last name</label>
          <input type="text" id="lastName" name="lastName" value="<c:out value='${form.lastName}'/>" autocomplete="family-name" required>
        </div>
      </div>
      <div class="field">
        <label for="email">Email</label>
        <input type="email" id="email" name="email" value="<c:out value='${form.email}'/>" autocomplete="email" required>
      </div>
      <div class="field">
        <label for="userName">Username</label>
        <input type="text" id="userName" name="userName" value="<c:out value='${form.userName}'/>" autocomplete="username" required>
      </div>
      <div class="field">
        <label for="password">Password</label>
        <input type="password" id="password" name="password" autocomplete="new-password" minlength="8" maxlength="72" required>
        <div class="hint">8 to 72 characters.</div>
      </div>
      <button class="btn btn-primary btn-block" type="submit">Create account</button>
    </form>

    <p class="switch">Already registered? <a href="${pageContext.request.contextPath}/login">Log in</a></p>
  </div>
</div>

<%@ include file="/WEB-INF/fragments/footer.jspf" %>
