package com.mypad.service;

import com.mypad.dto.WalletRequest;
import com.mypad.model.Wallet;
import com.mypad.repository.WalletRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class WalletService {

    private final WalletRepository walletRepository;

    public Wallet getOrCreateWallet() {
        return walletRepository.findAll().stream().findFirst()
                .orElseGet(() -> walletRepository.save(Wallet.builder().build()));
    }

    public Wallet saveOrUpdate(WalletRequest request) {
        Wallet wallet = getOrCreateWallet();
        wallet.setInitialAmount(request.getInitialAmount());
        return walletRepository.save(wallet);
    }
}
