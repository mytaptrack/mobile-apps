package com.mytaptrack.models

import android.util.Base64
import android.util.Log
import javax.crypto.Cipher
import javax.crypto.spec.IvParameterSpec
import javax.crypto.spec.SecretKeySpec
import kotlin.random.Random

val alphanumericCharPool = ('a'..'z') + ('A'..'Z') + ('0'..'9')
fun generateRandomString(length: Int, charPool: List<Char>): String {
    return (1..length)
        .map { Random.nextInt(0, charPool.size) } // Get random indices within the charPool size
        .map { charPool[it] } // Map indices to characters from the pool
        .joinToString("") // Join the characters to form the string
}
fun getEncryptionSeed(): String {
    var retval: String = FileUtils.getInstance()!!.string("encryption")!!
    if(retval == "") {
        retval = generateRandomString(15, alphanumericCharPool)
        FileUtils.getInstance()!!.writeData("encryption", retval)
    }

    return retval
}

val iv = getEncryptionSeed()

const val STRING_TAG = "String"

fun String.encrypt(): String {
    val secretKeySpec = SecretKeySpec(iv.toByteArray(), "AES")
    val ivParameterSpec = IvParameterSpec(iv.toByteArray())

    val cipher = Cipher.getInstance("AES/GCM/NoPadding")
    cipher.init(Cipher.ENCRYPT_MODE, secretKeySpec, ivParameterSpec)

    val encryptedValue = cipher.doFinal(this.toByteArray())
    return Base64.encodeToString(encryptedValue, Base64.DEFAULT)
}

fun String.decrypt(): String? {
    val secretKeySpec = SecretKeySpec(iv.toByteArray(), "AES")
    val ivParameterSpec = IvParameterSpec(iv.toByteArray())

    val cipher = Cipher.getInstance("AES/GCM/NoPadding")
    cipher.init(Cipher.DECRYPT_MODE, secretKeySpec, ivParameterSpec)

    try {
        val decryptedByteValue = cipher.doFinal(Base64.decode(this, Base64.DEFAULT))
        return String(decryptedByteValue)
    } catch (err: Exception) {
        Log.e(STRING_TAG, "Error decrypting data: ${err.message}")
    }
    return null
}