// Package criptopay provides cryptographic functions for communication with Entrepay.
package criptopay

import (
	"crypto/cipher"
	"crypto/des"
	"encoding/hex"
	"fmt"
	"os"
	"strings"
)

const keyEnvVar3des = "CRIPTOPAY_KEY_3DES"
const keyEnvVarRmac = "CRIPTOPAY_KEY_RMAC"

// padZero pads data to 8-byte blocks with zeros (financial standard, not PKCS5/7).
func padZero(data []byte) []byte {
	blockSize := 8
	if len(data)%blockSize == 0 {
		return data
	}
	padLen := blockSize - (len(data) % blockSize)
	padding := make([]byte, padLen)
	return append(data, padding...)
}

// Criptopay3DES encrypts plaintext using 3DES-EDE-CBC with zero IV and zero padding.
// Key (16 or 24 bytes hex) is read from CRIPTOPAY_KEY_3DES environment variable.
// Returns uppercase hexadecimal ciphertext.
func Criptopay3DES(plaintext string) (string, error) {
	keyHex := os.Getenv(keyEnvVar3des)
	if keyHex == "" {
		return "", fmt.Errorf("CRIPTOPAY_KEY_3DES environment variable not set")
	}

	key, err := hex.DecodeString(keyHex)
	if err != nil {
		return "", fmt.Errorf("invalid key format: %w", err)
	}

	if len(key) != 16 && len(key) != 24 {
		return "", fmt.Errorf("key must be 16 or 24 bytes, got %d", len(key))
	}

	// Expand 16-byte key to 24 bytes (K1||K2||K1) for 3DES-EDE
	if len(key) == 16 {
		expandedKey := make([]byte, 24)
		copy(expandedKey[0:8], key[0:8])
		copy(expandedKey[8:16], key[8:16])
		copy(expandedKey[16:24], key[0:8])
		key = expandedKey
	}

	data := padZero([]byte(plaintext))

	block, err := des.NewTripleDESCipher(key)
	if err != nil {
		return "", fmt.Errorf("failed to create cipher: %w", err)
	}

	iv := make([]byte, 8)
	mode := cipher.NewCBCEncrypter(block, iv)

	ciphertext := make([]byte, len(data))
	mode.CryptBlocks(ciphertext, data)

	return strings.ToUpper(hex.EncodeToString(ciphertext)), nil
}

// encryptDES encrypts data using DES-CBC with zero IV and zero padding.
func encryptDES(data []byte, key []byte) ([]byte, error) {
	if len(key) != 8 {
		return nil, fmt.Errorf("DES key must be exactly 8 bytes, got %d", len(key))
	}

	data = padZero(data)

	block, err := des.NewCipher(key)
	if err != nil {
		return nil, fmt.Errorf("failed to create DES cipher: %w", err)
	}

	iv := make([]byte, 8)
	mode := cipher.NewCBCEncrypter(block, iv)

	ciphertext := make([]byte, len(data))
	mode.CryptBlocks(ciphertext, data)

	return ciphertext, nil
}

// decryptDES decrypts data using DES-CBC with zero IV.
func decryptDES(data []byte, key []byte) ([]byte, error) {
	if len(key) != 8 {
		return nil, fmt.Errorf("DES key must be exactly 8 bytes, got %d", len(key))
	}

	block, err := des.NewCipher(key)
	if err != nil {
		return nil, fmt.Errorf("failed to create DES cipher: %w", err)
	}

	iv := make([]byte, 8)
	mode := cipher.NewCBCDecrypter(block, iv)

	plaintext := make([]byte, len(data))
	mode.CryptBlocks(plaintext, data)

	return plaintext, nil
}

// CriptopayRMAC generates a Retail MAC (ANSI X9.19) for the given message.
// Key (16 bytes hex) is read from CRIPTOPAY_KEY_RMAC environment variable.
// Returns first 4 bytes (8 hex chars) of the MAC in uppercase.
func CriptopayRMAC(message string) (string, error) {
	keyHex := os.Getenv(keyEnvVarRmac)
	if keyHex == "" {
		return "", fmt.Errorf("CRIPTOPAY_KEY_RMAC environment variable not set")
	}

	key, err := hex.DecodeString(keyHex)
	if err != nil {
		return "", fmt.Errorf("invalid key format: %w", err)
	}

	if len(key) != 16 {
		return "", fmt.Errorf("key must be 16 bytes (32 hex chars), got %d", len(key))
	}

	key1 := key[0:8]
	key2 := key[8:16]

	data := []byte(message)

	mac, err := encryptDES(data, key1)
	if err != nil {
		return "", fmt.Errorf("failed to encrypt with K1: %w", err)
	}

	if len(mac) < 8 {
		return "", fmt.Errorf("encrypted data too short: %d bytes", len(mac))
	}
	lastBlock := mac[len(mac)-8:]

	decrypted, err := decryptDES(lastBlock, key2)
	if err != nil {
		return "", fmt.Errorf("failed to decrypt with K2: %w", err)
	}

	newBlock, err := encryptDES(decrypted, key1)
	if err != nil {
		return "", fmt.Errorf("failed to encrypt with K1: %w", err)
	}

	result := strings.ToUpper(hex.EncodeToString(newBlock))
	if len(result) < 8 {
		return "", fmt.Errorf("result too short: %d characters", len(result))
	}

	return result[0:8], nil
}
