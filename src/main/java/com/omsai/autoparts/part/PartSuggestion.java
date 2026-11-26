package com.omsai.autoparts.part;

import java.math.BigDecimal;

public record PartSuggestion(Long id, String name, String brand, BigDecimal price, BigDecimal gstRate, int stock) {
    static PartSuggestion from(Part p) {
        return new PartSuggestion(p.getId(), p.getName(), p.getBrand(), p.getPrice(), p.getGstRate(), p.getStock());
    }
}
