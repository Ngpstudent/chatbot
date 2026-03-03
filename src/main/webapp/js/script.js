function sendMessage() {
    var inputField = document.getElementById("userInput");
    var message = inputField.value.trim();
    if (message === "") return;

    appendMessage(message, 'user-message');
    inputField.value = "";

    // Simulate server call or call actual Servlet
    // In a real deployment, this would be an AJAX request to /ChatServlet
    // For specific keywords, we can simulate the AR response here if backend isn't running

    if (message.toLowerCase().includes("ar") || message.toLowerCase().includes("show")) {
        appendMessage("Activating AR Assistance Module...", 'bot-message');

        let type = 'general';
        if (message.toLowerCase().includes("cpr") || message.toLowerCase().includes("heart")) type = 'cpr';
        else if (message.toLowerCase().includes("burn")) type = 'burn';

        setTimeout(() => openAR(type), 1000);
    } else {
        // Fallback for demo if no backend:
        // delayedReply(message);

        // Actual AJAX call
        fetch('ChatServlet', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/x-www-form-urlencoded',
            },
            body: 'message=' + encodeURIComponent(message)
        })
            .then(response => response.text())
            .then(data => {
                appendMessage(data, 'bot-message');
            })
            .catch(error => {
                console.error('Error:', error);
                // Fallback if servlet not reachable
                delayedReply(message);
            });
    }
}

function appendMessage(text, className) {
    var chatWindow = document.getElementById("chat-window");
    var msgDiv = document.createElement("div");
    msgDiv.className = "message " + className;
    msgDiv.innerHTML = "<p>" + text + "</p>";
    chatWindow.appendChild(msgDiv);
    chatWindow.scrollTop = chatWindow.scrollHeight;
}

function delayedReply(userMsg) {
    setTimeout(function () {
        var reply = "I am processing your request... (Backend not connected)";
        if (userMsg.toLowerCase().includes("fever")) reply = "For fever, stay hydrated and rest. Determine if it is high (>102F).";
        else if (userMsg.toLowerCase().includes("burn")) reply = "For burns, run cool water immediately. <br><button onclick=\"openAR('burn')\">Show me how (AR)</button>";
        else if (userMsg.toLowerCase().includes("chest pain") || userMsg.toLowerCase().includes("heart")) reply = "<b>CRITICAL:</b> Call emergency services immediately. Have the patient sit down and rest. Loosen tight clothing.";
        else if (userMsg.toLowerCase().includes("cut") || userMsg.toLowerCase().includes("bleeding")) reply = "Apply pressure with a clean cloth. Elevate the injury. If bleeding is heavy, seek medical help.";
        appendMessage(reply, 'bot-message');
    }, 1000);
}

function startVoice() {
    if (!('webkitSpeechRecognition' in window) && !('SpeechRecognition' in window)) {
        alert("Your browser does not support voice recognition. Please use Google Chrome or Edge.");
        return;
    }

    var SpeechRecognition = window.SpeechRecognition || window.webkitSpeechRecognition;
    var recognition = new SpeechRecognition();

    recognition.lang = 'en-US';
    recognition.interimResults = false;
    recognition.maxAlternatives = 1;

    var voiceBtn = document.getElementById("voiceBtn");

    recognition.onstart = function () {
        voiceBtn.classList.add("listening");
        document.getElementById("userInput").placeholder = "Listening...";
    };

    recognition.onend = function () {
        voiceBtn.classList.remove("listening");
        document.getElementById("userInput").placeholder = "Type your symptom here... (e.g., 'I have a burn' or 'chest pain')";
    };

    recognition.onresult = function (event) {
        var transcript = event.results[0][0].transcript;
        document.getElementById("userInput").value = transcript;
        // Optional: Auto-send the message if desired
        // sendMessage(); 
    };

    recognition.onerror = function (event) {
        console.error("Speech recognition error", event.error);
        voiceBtn.classList.remove("listening");
        document.getElementById("userInput").placeholder = "Error. Try again.";
    };

    recognition.start();
}

// AR Module Functions
// AR Module Functions
// Global variable to hold animation interval
var animationInterval = null;

function closeAR() {
    var modal = document.getElementById("ar-modal");
    modal.style.display = "none";

    // Stop animation
    if (animationInterval) {
        clearInterval(animationInterval);
        animationInterval = null;
    }

    // Stop all media tracks to release camera
    var video = document.getElementById("arVideo");
    if (video.srcObject) {
        let tracks = video.srcObject.getTracks();
        tracks.forEach(track => track.stop());
        video.srcObject = null;
    }
    video.style.display = "block";
}

function openAR(type) {
    var modal = document.getElementById("ar-modal");
    modal.style.display = "flex";

    var animContainer = document.getElementById("ar-anim-container");
    var instructionText = document.getElementById("ar-instruction-text");

    // Reset content
    animContainer.innerHTML = '';

    // Clear any previous interval
    if (animationInterval) clearInterval(animationInterval);

    // Set content and start animation based on type
    if (type === 'cpr') {
        instructionText.innerText = 'CPR Guide: Push fast and hard in the center of the chest.';
        playAnimation(animContainer, 'cpr', 600); // 600ms per beat
    } else if (type === 'burn') {
        instructionText.innerText = 'Burn Guide: Hold burned area under cool running water.';
        playAnimation(animContainer, 'burn', 500);
    } else {
        instructionText.innerHTML = 'Align camera with the patient...<br><br><small>(Type "CPR" or "Burn" to see specific animations)</small>';
    }

    var video = document.getElementById("arVideo");
    video.style.display = "block";

    // Access Camera
    if (navigator.mediaDevices && navigator.mediaDevices.getUserMedia) {
        navigator.mediaDevices.getUserMedia({ video: { facingMode: "environment" } })
            .then(function (stream) {
                video.srcObject = stream;
                video.play();
                document.querySelector('.camera-feed-simulation').style.background = "black";
            })
            .catch(function (error) {
                console.error("Camera access error:", error);
                handleCameraError(document.querySelector('.camera-feed-simulation'), error);
            });
    } else {
        handleCameraError(document.querySelector('.camera-feed-simulation'), { name: 'NotSupportedError' });
    }
}

function playAnimation(container, type, intervalDuration) {
    // Determine frames based on type
    let frames = [];
    if (type === 'cpr') {
        frames = ['images/cpr_frame_1.png', 'images/cpr_frame_2.png'];
    } else if (type === 'burn') {
        frames = ['images/burn_frame_1.png', 'images/burn_frame_2.png'];
    }

    if (frames.length === 0) return;

    // Create image element
    let img = document.createElement('img');
    img.className = 'ar-animated-overlay';
    img.src = frames[0];
    container.appendChild(img);

    let frameIndex = 0;

    // Start animation loop
    animationInterval = setInterval(() => {
        frameIndex = (frameIndex + 1) % frames.length;
        img.src = frames[frameIndex];
    }, intervalDuration);
}

function handleCameraError(container, error) {
    let message = "Camera access denied or unavailable.";
    if (error && error.name === 'NotAllowedError') {
        message = "Camera permission denied. Please enable camera access in your browser settings.";
    } else if (error && error.name === 'NotFoundError') {
        message = "No camera device found.";
    }

    if (!container.innerHTML || container.innerHTML.includes("3D Mode")) {
        // Keep existing animation if it's there, but add warning? 
        // Or just replace with the placeholder which says "3D Mode Active"
        container.innerHTML = '<div class="model-viewer-placeholder">' + message + ' <br> <span style="font-size:0.8em; color: green;">3D Mode Active (Simulation)</span></div>';
    }
}



// Allow 'Enter' key to send
document.getElementById("userInput").addEventListener("keypress", function (event) {
    if (event.key === "Enter") {
        sendMessage();
    }
});
