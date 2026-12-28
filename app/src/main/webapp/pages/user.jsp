<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Welcome</title>
</head>
<body>
<h1 style="color:blue;" align="center">Welcome <c:out value="${username}"/></h1>
<p align="center">You are logged in to the DevOps Project 01 Java login application.</p>
<p align="center"><a href="home">Sign out</a></p>
</body>
</html>
