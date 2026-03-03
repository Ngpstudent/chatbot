<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <!DOCTYPE html>
    <html>

    <head>
        <meta charset="UTF-8">
        <title>MEDIBOT - intelligent Medical Assistant</title>
        <link rel="stylesheet" type="text/css" href="css/style.css">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
    </head>

    <body>

        <div class="main-container">
            <div class="chat-header">
                <h1>MEDIBOT <span>+</span></h1>
                <p>Your First Aid Assistant</p>
            </div>

            <div id="chat-window" class="chat-window">
                <div class="message bot-message">
                    <p>Hello! I am MEDIBOT. I can help you with first-aid advice and symptom analysis. Please describe
                        your emergency or symptom.</p>
                </div>
            </div>

            <div class="input-area">
                <input type="text" id="userInput"
                    placeholder="Type your symptom here... (e.g., 'I have a burn' or 'chest pain')">
                <button onclick="sendMessage()">Send</button>
                <button id="voiceBtn" onclick="startVoice()" class="voice-btn">🎤</button>
            </div>

            <!-- AR Module Trigger (Simulation) -->
            <div id="ar-modal" class="ar-modal">
                <div class="ar-content">
                    <span class="close" onclick="closeAR()">&times;</span>
                    <h2>AR First Aid Guide</h2>
                    <p>Scanning surface...</p>
                    <div class="camera-feed-simulation">
                        <video id="arVideo" autoplay playsinline></video>

                        <div id="ar-anim-container" class="ar-anim-container"></div>
                    </div>
                    <p id="ar-instruction-text">Align camera with the patient...</p>

                    <div class="ar-controls">
                        <button class="ar-btn" onclick="openAR('cpr')">CPR Guide</button>
                        <button class="ar-btn" onclick="openAR('burn')">Burn Guide</button>
                    </div>
                </div>
            </div>

        </div>

        <script src="js/script.js?v=<%= System.currentTimeMillis() + 5 %>"></script>

    </body>

    </html>