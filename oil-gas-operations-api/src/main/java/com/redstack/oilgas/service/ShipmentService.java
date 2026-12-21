package com.redstack.oilgas.service;

import com.redstack.oilgas.dto.DtoMapper;
import com.redstack.oilgas.dto.ShipmentDTO;
import com.redstack.oilgas.entity.Customer;
import com.redstack.oilgas.entity.Shipment;
import com.redstack.oilgas.entity.StorageTank;
import com.redstack.oilgas.exception.BusinessRuleException;
import com.redstack.oilgas.exception.ResourceNotFoundException;
import com.redstack.oilgas.repository.ShipmentRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
public class ShipmentService {

    private final ShipmentRepository shipmentRepository;
    private final StorageTankService storageTankService;
    private final CustomerService customerService;

    @Transactional
    public ShipmentDTO dispatch(ShipmentDTO dto) {
        StorageTank tank = storageTankService.findActiveEntity(dto.getStorageTankId());
        Customer customer = customerService.findActiveEntity(dto.getCustomerId());
        if (dto.getVolume() > tank.getCurrentLevel()) {
            throw new BusinessRuleException("Shipment volume (" + dto.getVolume()
                    + ") exceeds tank currentLevel (" + tank.getCurrentLevel() + ")");
        }
        tank.setCurrentLevel(tank.getCurrentLevel() - dto.getVolume());
        storageTankService.saveEntity(tank);

        Shipment shipment = new Shipment();
        shipment.setShipmentDate(dto.getShipmentDate());
        shipment.setVolume(dto.getVolume());
        shipment.setDestination(dto.getDestination());
        shipment.setStatus(dto.getStatus());
        shipment.setStorageTank(tank);
        shipment.setCustomer(customer);
        return convertToDTO(shipmentRepository.save(shipment));
    }

    public List<ShipmentDTO> getAll() {
        return convertToDTO(shipmentRepository.findByIsActiveTrue());
    }

    public ShipmentDTO getById(Long id) {
        return convertToDTO(findActiveEntity(id));
    }

    @Transactional
    public ShipmentDTO update(Long id, ShipmentDTO dto) {
        Shipment shipment = findActiveEntity(id);
        StorageTank tank = storageTankService.findActiveEntity(dto.getStorageTankId());
        Customer customer = customerService.findActiveEntity(dto.getCustomerId());
        shipment.setShipmentDate(dto.getShipmentDate());
        shipment.setVolume(dto.getVolume());
        shipment.setDestination(dto.getDestination());
        shipment.setStatus(dto.getStatus());
        shipment.setStorageTank(tank);
        shipment.setCustomer(customer);
        return convertToDTO(shipmentRepository.save(shipment));
    }

    @Transactional
    public void softDelete(Long id) {
        Shipment shipment = findActiveEntity(id);
        shipment.setIsActive(false);
        shipmentRepository.save(shipment);
    }

    public Shipment findActiveEntity(Long id) {
        if (id == null) {
            throw new ResourceNotFoundException("Shipment id must not be null");
        }
        return shipmentRepository.findByIdAndIsActiveTrue(id)
                .orElseThrow(() -> new ResourceNotFoundException("Shipment not found with id: " + id));
    }

    public ShipmentDTO convertToDTO(Shipment entity) {
        return DtoMapper.convertToDTO(entity);
    }

    public List<ShipmentDTO> convertToDTO(List<Shipment> entities) {
        return DtoMapper.convertToShipmentDTOs(entities);
    }
}
