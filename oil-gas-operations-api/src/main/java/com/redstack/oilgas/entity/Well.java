package com.redstack.oilgas.entity;

import com.fasterxml.jackson.annotation.JsonIgnore;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.OneToMany;
import jakarta.persistence.Table;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.util.ArrayList;
import java.util.List;

@Getter
@Setter
@NoArgsConstructor
@Entity
@Table(name = "wells")
public class Well extends BaseClass {

    @Column(nullable = false, unique = true, length = 50)
    private String wellCode;

    @Column(nullable = false)
    private Double depth;

    @Column(nullable = false, length = 50)
    private String type;

    @Column(nullable = false, length = 30)
    private String status;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "oil_field_id", nullable = false)
    private OilField oilField;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "rig_id")
    private Rig rig;

    @JsonIgnore
    @OneToMany(mappedBy = "well")
    private List<ProductionReading> productionReadings = new ArrayList<>();
}
