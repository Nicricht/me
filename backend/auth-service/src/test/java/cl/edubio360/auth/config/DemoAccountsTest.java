package cl.edubio360.auth.config;

import cl.edubio360.auth.dto.UserRequest;
import cl.edubio360.auth.repository.UserRepository;
import cl.edubio360.auth.service.UserService;
import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;

import java.util.Set;
import java.util.stream.Collectors;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

class DemoAccountsTest {
    @Test
    void createsThreeRolesWithoutOverwritingExistingAccounts() {
        UserRepository users = mock(UserRepository.class);
        UserService service = mock(UserService.class);
        DemoAccounts.seed(users, service, "test-local-12345");
        var requests = ArgumentCaptor.forClass(UserRequest.class);
        verify(service, times(3)).crear(requests.capture());
        assertEquals(Set.of("ADMIN", "STUDENT", "ORIENTADOR"),
                requests.getAllValues().stream().map(UserRequest::role).collect(Collectors.toSet()));
        assertTrue(requests.getAllValues().stream().allMatch(UserRequest::active));
        clearInvocations(service);
        when(users.existsByEmailIgnoreCase(anyString())).thenReturn(true);
        DemoAccounts.seed(users, service, "test-local-12345");
        verifyNoInteractions(service);
    }

    @Test
    void rejectsMissingOrWeakPasswordBeforeCreatingAnyAccount() {
        UserRepository users = mock(UserRepository.class);
        UserService service = mock(UserService.class);
        assertThrows(IllegalArgumentException.class, () -> DemoAccounts.seed(users, service, "1234"));
        assertThrows(IllegalArgumentException.class, () -> DemoAccounts.seed(users, service, ""));
        verifyNoInteractions(users, service);
    }
}
