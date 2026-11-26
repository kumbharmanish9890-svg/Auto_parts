package com.omsai.autoparts.part;

import java.util.List;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface PartRepository extends JpaRepository<Part, Long> {

    // Names that start with the text come first, then names that merely contain it.
    @Query("""
        select p from Part p
        where p.active = true and lower(p.name) like lower(concat('%', :q, '%'))
        order by case when lower(p.name) like lower(concat(:q, '%')) then 0 else 1 end, p.name
        """)
    List<Part> suggest(@Param("q") String q, Pageable pageable);
}
