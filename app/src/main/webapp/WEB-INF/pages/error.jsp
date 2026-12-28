<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isErrorPage="true"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Something went wrong"/>
<%@ include file="/WEB-INF/fragments/header.jspf" %>

<div class="auth">
  <div class="card auth-card text-center">
    <h1>
      <c:choose>
        <c:when test="${status == 404}">Page not found</c:when>
        <c:when test="${status == 403}">Request blocked</c:when>
        <c:otherwise>Something went wrong</c:otherwise>
      </c:choose>
    </h1>
    <p class="sub">
      <c:choose>
        <c:when test="${status == 404}">We could not find that page.</c:when>
        <c:when test="${status == 403}">Your session may have expired. Go back, reload the page and try again.</c:when>
        <c:otherwise>An unexpected error occurred. Please try again in a moment.</c:otherwise>
      </c:choose>
    </p>
    <a class="btn btn-primary" href="${pageContext.request.contextPath}/">Back to home</a>
  </div>
</div>

<%@ include file="/WEB-INF/fragments/footer.jspf" %>
