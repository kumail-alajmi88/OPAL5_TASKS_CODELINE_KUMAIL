package com.redstack.oilgas.entity;

import com.fasterxml.jackson.annotation.JsonIgnore;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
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
@Table(name = "oil_fields")
public class OilField extends BaseClass {

    @Column(nullable = false, length = 100)
    private String name;

    @Column(nullable = false, length = 150)
    private String location;

    @Column(nullable = false, length = 100)
    private String region;

    @JsonIgnore
    @OneToMany(mappedBy = "oilField")
    private List<Well> wells = new ArrayList<>();

    @JsonIgnore
    @OneToMany(mappedBy = "oilField")
    private List<StorageTank> storageTanks = new ArrayList<>();
}
