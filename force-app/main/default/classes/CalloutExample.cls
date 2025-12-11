public with sharing class CalloutExample {
    

    // Callout to dummyjson.com user endpoint
    public static void getDummyJsonSingleUser(String userId) {
        
        HttpRequest request = new HttpRequest();

        request.setEndpoint('callout:DummyJsonUser' + '/' + userId);
        request.setMethod('GET');

        Http http = new Http();
        HttpResponse response = http.send(request);
        System.debug(response.getBody()); // Log the JSON response
        System.debug(response.getStatusCode());
        System.debug(response.getStatus());

        if(response.getStatusCode() == 200) {
            // Create contact from JSON response
            Contact cont = createContactFromJson(response.getBody()); // Call helper method to create contact from JSON response
            System.debug(cont);

            // Dynamically log all field names and values of the created contact
            // this is called introspection in programming
            Schema.SObjectType contactType = Contact.SObjectType;
            Map<String, Schema.SObjectField> fieldMap = contactType.getDescribe().fields.getMap();
            for(String fieldName : fieldMap.keySet()) {
                System.debug('Field Name: ' + fieldName + ' | Field Value: ' + cont.get(fieldName));
            }
        }
    }

    private static Contact createContactFromJson(String jsonResponse) {
        // The JSON.deserializeUntyped() method converts the JSON string into a Map<String, Object>, allowing us to access individual fields using key names. Type casting is essential since map values are returned as Object types.
        
        Map<String,Object> jsonMap = (Map<String,Object>) JSON.deserializeUntyped(jsonResponse); 
        System.debug(jsonMap); // Log the entire map
        System.debug(jsonMap.get('firstName'));
        System.debug(jsonMap.get('lastName'));

        Contact cont = new Contact();
        cont.FirstName = (String) jsonMap.get('firstName');
        cont.LastName = (String) jsonMap.get('lastName');
        cont.Email = (String) jsonMap.get('email');
        cont.Phone = (String) jsonMap.get('phone');
        cont.Birthdate = Date.valueOf((String) jsonMap.get('birthDate'));

        Map<String,Object> addressMap = (Map<String,Object>) jsonMap.get('address');
        System.debug(addressMap);
        cont.MailingStreet = (String) addressMap.get('address');
        cont.MailingCity = (String) addressMap.get('city');
        cont.MailingState = (String) addressMap.get('state');
        cont.MailingPostalCode = (String) addressMap.get('postalCode');
        cont.MailingCountry = (String) addressMap.get('country');

        insert cont; // Insert the contact into Salesforce
        return cont;
    }

    // POST information to dummyjson.com user endpoint
    public static void postDummyJsonSingleUser(String contactId) {
        
        HttpRequest request = new HttpRequest();

        request.setEndpoint('callout:DummyJsonUser' + '/add'); // Named Credential https://dummyjson.com/users/add
        request.setMethod('POST');
        // request.setHeader('Content-Type', 'application/json'); // Not needed if using Named Credential
        //request.setBody('{"firstName":"Amit", "lastName":"Kapila", "email":"amitkapila@hotmail.com"}');
        request.setBody(generateDummyJsonUserPayload(contactId));

        Http http = new Http();
        HttpResponse response = http.send(request);

        System.debug(response.getStatusCode());
        System.debug(response.getStatus());

        if (response.getStatusCode() >= 200 || response.getStatusCode() < 300) {
            // Create contact from JSON response
            system.debug('Success: contact created in dummyjson system');
            System.debug(response.getBody());
        }

    }

    private static String generateDummyJsonUserPayload(String contactId) {
        Contact cont = [SELECT Id, FirstName, LastName, Email, Phone FROM Contact WHERE Id = :contactId];
        Map<String, Object> jsonMap = new Map<String, Object>();
        jsonMap.put('firstName', cont.FirstName);
        jsonMap.put('lastName', cont.LastName);
        jsonMap.put('email', cont.Email);
        jsonMap.put('phone', cont.Phone);

        String jsonPayload = JSON.serialize(jsonMap);
        System.debug('Payload being sent to url: ' + jsonPayload);

        return jsonPayload;
    }
}