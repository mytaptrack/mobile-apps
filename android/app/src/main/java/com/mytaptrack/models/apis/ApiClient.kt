package com.mytaptrack.models.apis

import android.util.Log
import com.mytaptrack.models.types.*
import okhttp3.*
import okhttp3.MediaType.Companion.toMediaTypeOrNull
import okhttp3.RequestBody.Companion.toRequestBody
import java.text.DateFormat
import java.text.SimpleDateFormat
import java.util.*
import kotlinx.serialization.*
import kotlinx.serialization.json.Json
import com.mytaptrack.models.FileUtils
import com.mytaptrack.models.types.QRCodeEndpointsConfig

class ApiClient {
    companion object {
        private const val TAG = "ApiClient"
        private val instance: ApiClient = ApiClient()

        fun instance(): ApiClient {
            return instance
        }

        fun dateString(): String {
            val tz = TimeZone.getTimeZone("GMT")
            val df: DateFormat = SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", Locale.US)
            df.timeZone = tz
            val retval = df.format(Date())
            print("Time generated")
            println(retval)

            return retval
        }

    }

    private val client: OkHttpClient = OkHttpClient()
    private var endpoint: String = ""
    private var endpointV3: String = ""
    private var apiKey: String = ""

    var token: String
    private var _deviceId: String
    var deviceName: String
    val version = "3.0"

    var deviceId: String
        get() = _deviceId
        set(value) {
            _deviceId = value
        }

    init {
        _deviceId = ""
        deviceName = ""
        token = ""

        // The default timeZone on DateFormatter is the device’s
        // local time zone. Set timeZone to UTC to get UTC time.
    }

    fun loadConfig() {
        val endpointString = FileUtils.getInstance()!!.string("QRCodeEndpoints")!!
        if(endpointString != "") {
            val config: QRCodeEndpointsConfig = Json.decodeFromString(endpointString)
            endpoint = config.http + "/app"
            endpointV3 = config.http + "/v3/app"
            apiKey = config.key
        }
    }

    fun getDefinition(tokens: Array<String>): AppRetrievePostResponse? {
        Log.i("ApiClient", "Getting definitions from tokens")

        if (deviceId == "") {
            Log.i("ApiClient", "No device id while trying to retrieve data")
            return null
        }

        Log.i("ApiClient", "Constructing message")
        val jsonBodyDict = GetDefinitionRequest(
            GetDefinitionRequestDevice(deviceId, deviceName),
            tokens,
            GetDefinitionRequestNotifications(token)
        )

        Log.i(TAG, "Serializing message")
        val body: String = Json.encodeToString(jsonBodyDict)
        Log.i(TAG, "Body $body")

        Log.i(TAG, "Constructing request to $endpoint")
        val request = Request.Builder()
            .url(endpointV3)
            .header("x-api-key", apiKey)
            .post(body.toRequestBody("application/json".toMediaTypeOrNull()))
            .build()

        Log.i(TAG, "Executing request")
        try {
            val response = client.newCall(request).execute()
            val responseBody: String = response.body.string()
            Log.i(TAG, "Response returned")
            Log.i(TAG, responseBody)

            if (responseBody == "{\"message\":\"forbidden\"") {
                throw Exception("Authentication Failed")
            }
            return Json.decodeFromString(responseBody)
        } catch (error: Error) {
            Log.e(TAG, "Error during get definition request", error)
            return null
        }
    }

    fun remove(token: String) {
        val jsonBodyDict = GetDefinitionRequest(
            GetDefinitionRequestDevice(
                this.deviceId,
                this.deviceName
            ),
            arrayOf(token),
            GetDefinitionRequestNotifications(this.token)
        )

        Log.i(TAG, "Serializing message")
        val body: String = Json.encodeToString(jsonBodyDict)

        Log.i(TAG, "Constructing request")
        val request = Request.Builder()
            .url(endpoint)
            .header("x-api-key", apiKey)
            .delete(body.toRequestBody("application/json".toMediaTypeOrNull()))
            .build()

        Log.i(TAG, "Executing request")

        try {
            val response = client.newCall(request).execute()
            if(response.isSuccessful) {
                val responseBody: String = response.body.string()
                Log.i(TAG, responseBody)
            } else {
                Log.w(TAG, response.code.toString())
                Log.w(TAG, response.body.string())
                throw Exception("Failed to remove student")
            }
        } catch (err: java.lang.Exception) {
            Log.e(TAG, err.message.toString())
            throw err
        }
    }

    private fun sendTrackRequest(body: ApiTrackRequestBody): Boolean {

        val requestBody = Json.encodeToString(body)

        Log.i(TAG, "Constructing request")
        val request = Request.Builder()
            .url(endpoint)
            .header("x-api-key", apiKey)
            .header("Accept", "application/json")
            .put(requestBody.toRequestBody("application/json".toMediaTypeOrNull()))
            .build()

        Log.i(TAG, "Executing request")
        try {
            val response = client.newCall(request).execute()
            if(response.isSuccessful) {
                val responseBody: String = response.body.string()
                Log.i(TAG, responseBody)
                return true
            } else {
                Log.w(TAG, response.code.toString())
                Log.w(TAG, response.body.string())
            }
        } catch (err: Exception) {
            Log.e(TAG, err.message!!)
        }
        return false
    }

    private fun sendNotesRequest(body: ApiNoteRequestBody): Boolean {
        val requestBody = Json.encodeToString(body)

        Log.i(TAG,"Calling notes api")

        Log.i(TAG, "Constructing request")
        val request = Request.Builder()
            .url("$endpoint/notes")
            .header("x-api-key", apiKey)
            .header("Accept", "application/json")
            .put(requestBody.toRequestBody("application/json".toMediaTypeOrNull()))
            .build()

        try {
            Log.i(TAG, "Executing request")
            val response = client.newCall(request).execute()
            if(response.isSuccessful) {
                val responseBody: String = response.body.string()
                Log.i(TAG, "Note response $responseBody")
                return true
            } else {
                Log.e(TAG, "Note error ${response.code}")
            }
        } catch (err: Exception) {
            Log.e(TAG, err.message!!)
        }
        return false
    }

    fun dispatchMessage(body: IMessageQueueItem): Boolean {
        val messageDeviceId = if(body.deviceId == "") deviceId else body.deviceId
        if(body.note != null) {
            return sendNotesRequest(ApiNoteRequestBody(messageDeviceId, body.token, body.date, body.timezone, body.note!!.note, body.remove))
        }

        return sendTrackRequest(ApiTrackRequestBody(messageDeviceId, body.token, body.date, body.timezone, body.behaviorId, body.antecedent, body.consequence, body.remove))
    }
}
