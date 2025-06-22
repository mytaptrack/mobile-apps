package com.mytaptrack.models

import android.content.Context
import com.amplifyframework.api.aws.AWSApiPlugin
import com.amplifyframework.auth.cognito.AWSCognitoAuthPlugin
import com.amplifyframework.core.Amplify
import com.amplifyframework.core.AmplifyConfiguration
import com.mytaptrack.models.types.QRCodeEndpointsConfig
import kotlinx.serialization.json.Json
import org.json.JSONObject
import androidx.core.net.toUri
import kotlinx.serialization.encodeToString

class SystemConfig {
    companion object {
        private var _instance: SystemConfig? = null
        fun instance(): SystemConfig {
            if(_instance == null) {
                _instance = SystemConfig()
            }

            return _instance!!
        }
    }

    var endpoint: String = ""
    var endpointV3: String = ""
    var apiKey: String = ""
    private var _authConfig: String = ""
    private var _http: String = ""
    private var _pluginsAdded: Boolean = false

    val validConfig: Boolean
        get() = endpoint != ""

    fun loadConfig(context: Context) {
        val endpointString = FileUtils.instance().string("Endpoints")!!
        if(endpointString != "") {
            val config: QRCodeEndpointsConfig = Json.decodeFromString(endpointString)
            endpoint = config.http + "/app"
            endpointV3 = config.http + "/v3/app"
            _http = config.http
            apiKey = config.key
            _authConfig = config.authConfig
            this.configureAmplify(JSONObject(config.authConfig), context)
        }
    }

    fun configureAmplify(config: JSONObject, context: Context) {
        if(!_pluginsAdded) {
            Amplify.addPlugin(AWSCognitoAuthPlugin())
            Amplify.addPlugin(AWSApiPlugin())
        }

        Amplify.configure(AmplifyConfiguration.fromJson(config), context)
        _authConfig = config.toString()
    }

    fun setConfig(urlString: String): Boolean {
        val url = urlString.toUri()
        val http = url.getQueryParameter("http")
        val key = url.getQueryParameter("key")
        if(http != null && key != null) {
            endpoint = "${http}app"
            endpointV3 = "${http}v3/app"
            apiKey = key
            return true
        }
        return false
    }

    fun save() {
        FileUtils.instance().writeData("Endpoints", Json.encodeToString(QRCodeEndpointsConfig(_http, apiKey, _authConfig)))
    }
}