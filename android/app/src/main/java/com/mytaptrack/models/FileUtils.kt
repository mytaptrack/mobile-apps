package com.mytaptrack.models

import android.annotation.SuppressLint
import android.content.SharedPreferences
import java.io.InputStream

class FileUtils(private val preferences: SharedPreferences) {
    companion object {
        @SuppressLint("StaticFieldLeak")
        private var _instance: FileUtils? = null

        fun create(preferences: SharedPreferences) {
            _instance = FileUtils(preferences)
        }

        fun getInstance(): FileUtils? {
            return _instance
        }
    }

    private fun convertStreamToString(input: InputStream): String {
        val reader = input.bufferedReader()
        val sb = StringBuilder()
        var line: String?
        var firstLine = true
        while (reader.readLine().also { line = it } != null) {
            if (firstLine) {
                sb.append(line)
                firstLine = false
            } else {
                sb.append("\n").append(line)
            }
        }
        reader.close()
        return sb.toString()
    }

    fun string(key: String?, default: String = ""): String? {
        return this.preferences.getString(key, default)
    }
    fun bool(key: String): Boolean {
        return this.preferences.getBoolean(key, false)
    }

    fun writeData(key: String, data: String) {
        val edit = this.preferences.edit()
        edit.putString(key, data)
        edit.apply()
    }
    fun writeData(key: String, data: Boolean) {
        val edit = this.preferences.edit()
        edit.putBoolean(key, data)
        edit.apply()
    }
}