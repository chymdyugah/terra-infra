import json
import os
import urllib.request

def lambda_handler(event, context):
    # TODO implement
    detail = event.get('detail', {})
    user = detail.get('userIdentity', {})
    service = detail.get('eventSource')
    requestParameters = detail.get('requestParameters', {})
    eventTime = detail.get('eventTime', {})
    message = f"Dev Delete Event \nUser: {user['userName']} \nService: {service} \nRequest: {requestParameters} \nTime: {eventTime}"
    urllib.request.urlopen(
        urllib.request.Request(
            url='https://slack.com/api/chat.postMessage',
            headers={
                'Accept': 'application/json', 
                "Authorization": f"Bearer {os.getenv('SLACK_TOKEN')}",
                "Content-Type": "application/json"
            },
            method='POST',
            data=json.dumps({'channel': "C09PKC55DD3", 'text': message}).encode(),
        ),
        timeout=5
    )

    return {
        'statusCode': 200,
        'body': json.dumps('Hello from Lambda!')
    }
