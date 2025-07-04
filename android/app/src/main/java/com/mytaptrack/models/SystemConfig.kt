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
    var graphqlEndpoint: String = ""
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
            graphqlEndpoint = config.graphql
            _authConfig = config.authConfig
            this.configureAmplify(JSONObject(config.authConfig), context)
        }
    }

    fun configureAmplify(config: JSONObject, context: Context) {
        if(!_pluginsAdded) {
            Amplify.addPlugin(AWSCognitoAuthPlugin())
            Amplify.addPlugin(AWSApiPlugin())
            _pluginsAdded = true
        }

        if(_authConfig == "") {
            Amplify.configure(AmplifyConfiguration.fromJson(config), context)
            _authConfig = config.toString()
        }
    }

    fun setConfig(urlString: String): Boolean {
        try {
            val url = urlString.toUri()
            val http = url.getQueryParameter("http")
            val key = url.getQueryParameter("key")
            val graphql = url.getQueryParameter("graphql")
            
            if (http.isNullOrEmpty() || key.isNullOrEmpty()) {
                return false
            }

            // Ensure http parameter ends with trailing slash
            val normalizedHttp = http.let {
                if (!it.endsWith("/")) "$it/" else it
            }

            endpoint = "${normalizedHttp}app"
            endpointV3 = "${normalizedHttp}v3/app"
            _http = normalizedHttp
            apiKey = key
            graphqlEndpoint = graphql ?: ""
            return true
        } catch (e: Exception) {
            return false
        }
    }

    fun save() {
        FileUtils.instance().writeData("Endpoints", Json.encodeToString(QRCodeEndpointsConfig(_http, apiKey, _authConfig, graphqlEndpoint)))
    }
}