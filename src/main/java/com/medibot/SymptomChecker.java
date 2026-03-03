package com.medibot;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

/**
 * SymptomChecker Engine
 * Uses database to fetch symptom rules and logic.
 */
import javax.servlet.http.HttpSession;

public class SymptomChecker {

    // Fever Flow States
    private static final String FEVER_STATE = "FEVER_STATE";
    private static final String STATE_ASK_TEMP = "ASK_TEMP";
    private static final String STATE_ASK_DURATION = "ASK_DURATION";
    private static final String STATE_ASK_SYMPTOMS = "ASK_SYMPTOMS";
    private static final String STATE_ASK_AGE = "ASK_AGE";
    private static final String STATE_ASK_CHRONIC = "ASK_CHRONIC";

    // Session Keys for storing user data
    private static final String TEMP_VAL = "TEMP_VAL";
    private static final String DURATION_VAL = "DURATION_VAL";
    private static final String SYMPTOMS_VAL = "SYMPTOMS_VAL";
    private static final String AGE_VAL = "AGE_VAL";

    public SymptomChecker() {
    }

    public String analyzeSymptom(String userMessage, HttpSession session) {
        String lowerCaseMsg = userMessage.toLowerCase();

        // Check if we are already in a fever flow
        String currentState = (String) session.getAttribute(FEVER_STATE);

        if (currentState != null) {
            return handleFeverFlow(userMessage, session, currentState);
        }

        // General greeting
        if (lowerCaseMsg.contains("hello") || lowerCaseMsg.contains("hi")) {
            return "Hello! I am MEDIBOT. Please tell me your symptoms so I can help you.";
        } else if (lowerCaseMsg.contains("thank")) {
            return "You're welcome. Stay safe!";
        }

        // Detect Fever to start the flow
        if (lowerCaseMsg.contains("fever")) {
            session.setAttribute(FEVER_STATE, STATE_ASK_TEMP);
            return "I can help with that. First, exactly what is your temperature (in °F)?";
        }

        // Database Query Logic for other symptoms
        try (Connection conn = DBConnection.getConnection()) {
            if (conn != null) {
                String sql = "SELECT * FROM symptoms";
                PreparedStatement stmt = conn.prepareStatement(sql);
                ResultSet rs = stmt.executeQuery();

                while (rs.next()) {
                    String keyword = rs.getString("keyword");
                    if (lowerCaseMsg.contains(keyword.toLowerCase())) {
                        String condition = rs.getString("associated_condition");
                        String severity = rs.getString("severity_level");
                        String firstAid = rs.getString("first_aid_instructions");

                        String botResponse = "Symptom Detected: " + keyword + " (" + severity + ")\n" +
                                "Possible Condition: " + condition + "\n" +
                                "Advice: " + firstAid;

                        if (severity.equalsIgnoreCase("Urgent") || severity.equalsIgnoreCase("Emergency")) {
                            botResponse += "\n(AR Guide Available: Type 'Show me how' to see instructions)";
                        }
                        return botResponse;
                    }
                }
            } else {
                return "Error: Database connection failed. Please contact admin.";
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return "Error: Database query failed.";
        }

        return "I'm not sure I understand that symptom. Unexpected symptoms should be checked by a doctor. Can you describe it differently?";
    }

    private String handleFeverFlow(String message, HttpSession session, String state) {
        try {
            switch (state) {
                case STATE_ASK_TEMP:
                    double temp = parseTemperature(message);
                    if (temp == -1) {
                        return "Please enter a valid number for temperature (e.g., 99, 101.5).";
                    }
                    session.setAttribute(TEMP_VAL, temp);
                    session.setAttribute(FEVER_STATE, STATE_ASK_DURATION);
                    return "Since when do you have fever? (e.g., 1 day, 3 days)";

                case STATE_ASK_DURATION:
                    session.setAttribute(DURATION_VAL, message);
                    session.setAttribute(FEVER_STATE, STATE_ASK_SYMPTOMS);
                    return "Do you have any other symptoms like cold, cough, or body pain? (Yes/No/Describe)";

                case STATE_ASK_SYMPTOMS:
                    session.setAttribute(SYMPTOMS_VAL, message);
                    session.setAttribute(FEVER_STATE, STATE_ASK_AGE);
                    return "Are you below 12 years old or above 60? (Yes/No)";

                case STATE_ASK_AGE:
                    session.setAttribute(AGE_VAL, message);
                    session.setAttribute(FEVER_STATE, STATE_ASK_CHRONIC);
                    return "Do you have any chronic diseases (like Diabetes, BP, Heart issues)? (Yes/No)";

                case STATE_ASK_CHRONIC:
                    // Final step: Evaluate and clear state
                    String chronic = message;
                    double temperature = (Double) session.getAttribute(TEMP_VAL);

                    // Clear state
                    session.removeAttribute(FEVER_STATE);
                    session.removeAttribute(TEMP_VAL);
                    session.removeAttribute(DURATION_VAL);
                    session.removeAttribute(SYMPTOMS_VAL);
                    session.removeAttribute(AGE_VAL);

                    return generateDiagnosis(temperature, chronic);

                default:
                    session.removeAttribute(FEVER_STATE);
                    return "Something went wrong. Let's start over. Tell me your symptoms.";
            }
        } catch (Exception e) {
            session.removeAttribute(FEVER_STATE);
            return "I couldn't process that. Please mention your symptom again.";
        }
    }

    private double parseTemperature(String text) {
        try {
            return Double.parseDouble(text.replaceAll("[^0-9.]", ""));
        } catch (NumberFormatException e) {
            return -1;
        }
    }

    private String generateDiagnosis(double temp, String chronic) {
        StringBuilder advice = new StringBuilder();
        String condition = "";
        String action = "";

        // IEEE Safe Model Classification
        if (temp < 100) {
            condition = "Mild / Normal";
            action = "Rest + Hydration. Monitor temperature.";
        } else if (temp >= 100 && temp <= 102) {
            condition = "Moderate Fever";
            // Safe wording logic
            action = "Rest, stay hydrated. Over-the-counter fever reducers like paracetamol may help. Please consult a healthcare professional for correct dosage.";
        } else if (temp > 102 && temp <= 103) {
            condition = "High Fever";
            action = "Recommend Doctor Visit. Use cold compress.";
        } else {
            condition = "Severe / Emergency";
            action = "Seek Immediate medical help.";
        }

        advice.append("Analysis Complete:\n");
        advice.append("- Condition: ").append(condition).append("\n");
        advice.append("- Action: ").append(action).append("\n\n");

        // Mandatory Medical Disclaimer
        advice.append(
                "⚠️ DISCLAIMER: MEDIBOT provides general first-aid guidance and does not replace professional medical consultation.");

        return advice.toString();
    }
}
