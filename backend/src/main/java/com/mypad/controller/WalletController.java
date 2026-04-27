package com.mypad.controller;

import com.mypad.dto.WalletRequest;
import com.mypad.model.Wallet;
import com.mypad.service.WalletService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/wallet")
@RequiredArgsConstructor
public class WalletController {

    private final WalletService walletService;

    @PostMapping
    public ResponseEntity<Wallet> saveOrUpdate(@RequestBody WalletRequest request) {
        return ResponseEntity.ok(walletService.saveOrUpdate(request));
    }

    @GetMapping
    public ResponseEntity<Wallet> get() {
        return ResponseEntity.ok(walletService.getOrCreateWallet());
    }
}
