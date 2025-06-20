package com.mytaptrack.models

import android.util.Base64
import javax.crypto.*
import javax.crypto.spec.IvParameterSpec
import javax.crypto.spec.PBEKeySpec
import javax.crypto.spec.SecretKeySpec

class EncryptionUtils {
    private val secretKey = "tK5UTui+DPh8lIlBxya5XVsmeDCoUl6vHhdIESMB6sQ="
    private val salt = "O2ucjkiuMTQar5QbmngZ1zueHb1cmGCiUqdobEauzMUeaAhvKF0dMnRUFr8JhoLDyE2cmCYXvqZmleGM1xrk3LoW2S7Vruue9UR6NBKJoGWhU6VgcB9E7B7APDPwRaBSauA5Od1pWYSuPywDfOWOlOpIweNh0655ckLC2pSASO7d7oSpRxF0Sog6cK3Qe975OXKwie4m" // base64 decode => AiF4sa12SAfvlhiWu
    private val iv = "bVQzNFNhRkQ1Njc4UUFaWA==" // base64 decode => mT34SaFD5678QAZX
    private val encryptor: Cipher
    private val decryptor: Cipher

    init {
        val ivParameterSpec = IvParameterSpec(Base64.decode(iv, Base64.DEFAULT))

        val factory = SecretKeyFactory.getInstance("PBKDF2WithHmacSHA1")
        val spec =  PBEKeySpec(secretKey.toCharArray(), Base64.decode(salt, Base64.DEFAULT), 10000, 256)
        val tmp = factory.generateSecret(spec)
        val secretKey =  SecretKeySpec(tmp.encoded, "AES")

        encryptor = Cipher.getInstance("AES/GCM/NoPadding")
        encryptor.init(Cipher.ENCRYPT_MODE, secretKey, ivParameterSpec)

        decryptor = Cipher.getInstance("AES/GCM/NoPadding")
        decryptor.init(Cipher.DECRYPT_MODE, secretKey, ivParameterSpec)
    }

    fun encrypt(message: String): ByteArray? {
        /* Encrypt the message. */
        return encryptor.doFinal(message.toByteArray(charset("UTF-8")))
    }

    fun decrypt(cipherText: ByteArray?): String {
        /* Decrypt the message, given derived encContentValues and initialization vector. */

        return String(decryptor.doFinal(cipherText))
    }
}