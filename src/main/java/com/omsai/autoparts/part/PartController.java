package com.omsai.autoparts.part;

import jakarta.validation.constraints.Size;
import java.util.List;
import org.springframework.data.domain.PageRequest;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/parts")
@Validated
public class PartController {

    private final PartRepository repo;

    public PartController(PartRepository repo) {
        this.repo = repo;
    }

    /** Type-ahead: GET /api/parts/suggest?q=bra  -> up to 10 matches. */
    @GetMapping("/suggest")
    public List<PartSuggestion> suggest(@RequestParam @Size(min = 2, max = 50) String q) {
        return repo.suggest(q.trim(), PageRequest.of(0, 10)).stream().map(PartSuggestion::from).toList();
    }
}
