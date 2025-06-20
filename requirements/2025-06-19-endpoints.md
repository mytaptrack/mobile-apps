# API Types
There are two main types of APIs which are used in both android and ios. 

# HTTP API (HTTPS)
The first is an HTTP endpoint which is used for token based tracking. Token based tracking masks the student id while allowing access to retrieve information about the student from the servers. This information will contain behaviors and configurations allowing the apps to track behaviors, their durations (if applicable), ABC data and intensity. This API can also be used to retrieve login configurations.

# GraphQL Api
The graphql API is used after the user is authenticated to retrieve information about the logged in user's students, behaviors, and other configurations. This api is then used to track behavior based data for students retrieved by this method.
