package com.redstack.oilgas.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.LocalDate;

@Getter
@Setter
@NoArgsConstructor
@Entity
@Table(name = "production_readings")
public class ProductionReading extends BaseClass {

    @Column(nullable = false)
    private LocalDate readingDate;

    @Column(nullable = false)
    private Double oilVolume;

    @Column(nullable = false)
    private Double gasVolume;

    @Column(nullable = false)
    private Double waterVolume;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "well_id", nullable = false)
    private Well well;
}
