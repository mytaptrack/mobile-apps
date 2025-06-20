package com.mytaptrack.models
import com.amplifyframework.auth.cognito.AWSCognitoAuthPlugin
import com.amplifyframework.core.Amplify
import android.content.Context
import android.util.Log
import com.amplifyframework.auth.AuthChannelEventName
import com.amplifyframework.core.InitializationStatus
import com.amplifyframework.api.aws.AWSApiPlugin
import com.amplifyframework.auth.cognito.AWSCognitoAuthSession
import com.amplifyframework.auth.options.AuthFetchSessionOptions
import com.amplifyframework.hub.HubChannel
import com.mytaptrack.models.apis.QLClient
import com.mytaptrack.models.graphql.QLUser
import com.mytaptrack.models.graphql.QLUserMajorFeatures

class MttUser {
    companion object {
        var amplifyLoaded = false
    }
    val TAG = "MttUser"

    private var _signedIn = false
    var signedIn: Boolean
        get() { return _signedIn }
        set(value) {
            _signedIn = value
        }
    var userData: QLUser? = null

    var userLoadError: String = ""

    private var _onSignedInChange: (signedIn: Boolean) -> Unit = {}
    var onSignedInChange: (signedIn: Boolean) -> Unit
        get() { return _onSignedInChange }
        set(value) {
            if(value != null) {
                _onSignedInChange = value
                _onSignedInChange(_signedIn)
            } else {
                _onSignedInChange = {}
            }
        }

    val email: String
        get() { return userData?.email ?: "" }

    var firstName: String?
        get() { return userData?.firstName ?: "" }
        set(value) {
            userData!!.firstName = value
        }
    var lastName: String?
        get() { return userData?.lastName ?: "" }
        set(value) {
            userData!!.lastName = value
        }
    var name: String?
        get() { return userData?.name ?: "" }
        set(value) { userData!!.name = value }
    var state: String?
        get() { return userData?.state ?: "" }
        set(value) { userData!!.state = value }
    var majorFeatures: QLUserMajorFeatures?
        get() { return userData?.majorFeatures }
        set(value) { userData!!.majorFeatures = value }
    var terms: String?
        get() { return userData?.terms }
        set(value) { userData!!.terms = value }
    var termsAccepted: Boolean
        get() { return terms != null }
        set(value) {}
    var zip: String?
        get() { return userData?.zip ?: "" }
        set(value) { userData!!.zip = value }
    var id: String?
        get() { return userData?.id ?: "" }
        set(value) {  }

    fun load(context: Context) {
        if(!amplifyLoaded) {
            Amplify.addPlugin(AWSCognitoAuthPlugin())
            Amplify.addPlugin(AWSApiPlugin())
            Amplify.configure(context)
            amplifyLoaded = true
        }

        Amplify.Hub.subscribe(HubChannel.AUTH) {
            when (it.name) {
                InitializationStatus.SUCCEEDED.name -> {
                    println("Auth successfully initialized")
                    signedIn = true
                    loadUser()
                    _onSignedInChange(signedIn)
                }
                InitializationStatus.FAILED.name ->
                    println("Auth failed to succeed")

                else -> when (it.name) {
                    AuthChannelEventName.SIGNED_IN.name -> {
                        println("Auth just became signed in")
                        signedIn = true
                        loadUser()
                        _onSignedInChange(signedIn)
                    }

                    AuthChannelEventName.SIGNED_OUT.name -> {
                        println("Auth just became signed out")
                        signedIn = false
                        _onSignedInChange(signedIn)
                    }

                    AuthChannelEventName.SESSION_EXPIRED.name -> {
                        println("Auth session just expired")
                        Amplify.Auth.fetchAuthSession({
                            var session = it as AWSCognitoAuthSession
                            if(session.accessToken != null) {
                                signedIn = true
                                loadUser()
                                _onSignedInChange(signedIn)
                            } else {
                                Amplify.Auth.signOut {}
                                signedIn = false
                                _onSignedInChange(signedIn)
                            }
                        }, {
                            Amplify.Auth.signOut {}
                        })
                        signedIn = false
                        _onSignedInChange(signedIn)
                    }
                    AuthChannelEventName.USER_DELETED.name -> {
                        println("User has been deleted")
                        signedIn = false
                        _onSignedInChange(signedIn)
                    }

                    else ->
                        println("Unhandled Auth Event: ${it.name}")
                }
            }
        }
    }

    fun loadUser(callback: (user: MttUser) -> Unit = {}) {
        if(!signedIn) {
            callback(this)
            return
        }
        if(userData != null) {
            callback(this)
            return
        }
        try {
            userData = QLClient.getInstance().getUser()
            if(callback != null) {
                callback(this)
            }
        } catch (e: Exception) {
            if (e.cause?.message == "Failed to retrieve auth token from Cognito provider." ||
                e.cause?.cause?.message == "Failed to retrieve auth token from Cognito provider.") {
                Amplify.Auth.signOut {

                }
                signedIn = false
                _onSignedInChange(signedIn)
                if(callback != null) {
                    callback(this)
                }
            } else {
                callback(this)
            }
        }
    }

    fun signout() {
        Amplify.Auth.signOut {

        }
        signedIn = false
        _onSignedInChange(signedIn)
    }
}
