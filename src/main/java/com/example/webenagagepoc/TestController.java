package com.example.webenagagepoc;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.HashMap;

@RestController
@RequestMapping("messages")
public class TestController {

    private final HashMap<String, String> messageData = new HashMap<>();


    private TestController() {
        messageData.put("Bengal", "This is Bengali message");
        messageData.put("Default", "This is default message");
        messageData.put("Maharashtra", "This is Marathi message");
        messageData.put("Telangana", "This is Telugu message");
    }

    @GetMapping
    public ResponseEntity<?> getMessages() {
        return ResponseEntity.ok().body(messageData);
    }
}
