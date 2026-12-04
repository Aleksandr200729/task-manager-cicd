package by.edu.example.taskmanager.service;

import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.assertTrue;

class ControlledFailureTest {

    @Test
    void controlledFailure() {
        assertTrue(false, "Intentional CI failure");
    }
}
