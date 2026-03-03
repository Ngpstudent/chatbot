package com.medibot;

import java.io.IOException;
import java.io.PrintWriter;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

/**
 * Servlet implementation class ChatServlet
 * Handles user messages and returns bot responses.
 */
@WebServlet("/ChatServlet")
public class ChatServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private SymptomChecker symptomChecker;

    public void init() {
        symptomChecker = new SymptomChecker();
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // Set response content type
        response.setContentType("text/plain");
        response.setCharacterEncoding("UTF-8");

        // Get user message
        String userMessage = request.getParameter("message");
        PrintWriter out = response.getWriter();

        if (userMessage == null || userMessage.trim().isEmpty()) {
            out.write("Please say something.");
            return;
        }

        // Get session to track conversation state
        javax.servlet.http.HttpSession session = request.getSession(true);

        // Process message through Symptom Checker Engine
        String botResponse = symptomChecker.analyzeSymptom(userMessage, session);

        // Send response back to client
        out.write(botResponse);
    }
}
