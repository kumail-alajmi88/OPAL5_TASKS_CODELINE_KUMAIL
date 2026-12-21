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
@Table(name = "storage_tanks")
public class StorageTank extends BaseClass {

    @Column(nullable = false, unique = true, length = 50)
    private String tankCode;

    @Column(nullable = false)
    private Double capacity;

    @Column(nullable = false)
    private Double currentLevel;

    @Column(nullable = false, length = 60)
    private String product;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "oil_field_id", nullable = false)
    private OilField oilField;

    @JsonIgnore
    @OneToMany(mappedBy = "storageTank")
    private List<Shipment> shipments = new ArrayList<>();
}
