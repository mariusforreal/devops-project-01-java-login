<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Dashboard"/>
<%@ include file="/WEB-INF/fragments/header.jspf" %>

<div class="welcome">
  <div>
    <h1 class="page-title">Welcome, <c:out value="${username}"/></h1>
    <p>You are signed in<c:if test="${not empty memberSince}"> &middot; member since <c:out value="${memberSince}"/></c:if></p>
  </div>
</div>

<div class="grid grid-2">
  <div class="card">
    <h3>Your request was served by</h3>
    <c:choose>
      <c:when test="${instance.onAws}">
        <dl class="kv">
          <dt>EC2 instance</dt><dd class="mono"><c:out value="${instance.id}"/></dd>
          <dt>Availability zone</dt><dd><c:out value="${instance.zone}"/></dd>
          <dt>Status</dt><dd><span class="pill">healthy</span></dd>
        </dl>
        <p class="hint">The Application Load Balancer picked this server. Reload to see whether another one answers.</p>
      </c:when>
      <c:otherwise>
        <p>This copy is running locally, so there is no load balancer or EC2 instance involved.</p>
      </c:otherwise>
    </c:choose>
  </div>

  <div class="card">
    <h3>What just happened</h3>
    <ol class="steps">
      <li><strong>Load balancer</strong> received your request in a public subnet and chose a healthy server.</li>
      <li><strong>Tomcat on EC2</strong> in a private subnet checked your password against its BCrypt hash.</li>
      <li><strong>RDS MySQL</strong> in an isolated database subnet returned your account using a parameterised query.</li>
    </ol>
  </div>
</div>

<div class="card card-spaced">
  <h3>Where to go next</h3>
  <p>
    The whole environment, including the network, database, servers and this page, was created with Terraform and can be
    destroyed or recreated with a single command. See the project README for the architecture and the design decisions behind it.
  </p>
</div>

<%@ include file="/WEB-INF/fragments/footer.jspf" %>
