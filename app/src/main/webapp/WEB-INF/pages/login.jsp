<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Log in"/>
<%@ include file="/WEB-INF/fragments/header.jspf" %>

<div class="auth">
  <div class="card auth-card">
    <h1>Welcome back</h1>
    <p class="sub">Log in to see your dashboard.</p>

    <c:if test="${not empty errorMessage}">
      <div class="alert alert-error" role="alert"><c:out value="${errorMessage}"/></div>
    </c:if>

    <form method="post" action="${pageContext.request.contextPath}/login">
      <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
      <div class="field">
        <label for="userName">Username</label>
        <input type="text" id="userName" name="userName" value="<c:out value='${userName}'/>" autocomplete="username" required autofocus>
      </div>
      <div class="field">
        <label for="password">Password</label>
        <input type="password" id="password" name="password" autocomplete="current-password" required>
      </div>
      <button class="btn btn-primary btn-block" type="submit">Log in</button>
    </form>

    <p class="switch">New here? <a href="${pageContext.request.contextPath}/register">Create an account</a></p>
  </div>
</div>

<%@ include file="/WEB-INF/fragments/footer.jspf" %>
