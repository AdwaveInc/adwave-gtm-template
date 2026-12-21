___TERMS_OF_SERVICE___

By creating or modifying this file you agree to Google Tag Manager's Community
Template Gallery Developer Terms of Service available at
https://developers.google.com/tag-manager/gallery-tos (or such other URL as
Google may provide), as modified from time to time.


___INFO___

{
  "type": "TAG",
  "id": "cvt_temp_public_id",
  "version": 1,
  "securityGroups": [],
  "displayName": "Adwave Tag",
  "categories": [
    "ADVERTISING",
    "CONVERSIONS"
  ],
  "brand": {
    "id": "brand_dummy",
    "displayName": "Adwave"
  },
  "description": "Loads the Adwave tag, which counts visits, leads and sales from your Adwave ads. Add it on All Pages, and again on a purchase or lead trigger with the event type set.",
  "containerContexts": [
    "WEB"
  ]
}


___TEMPLATE_PARAMETERS___

[
  {
    "type": "TEXT",
    "name": "token",
    "displayName": "Tag token",
    "simpleValueType": true,
    "help": "In Adwave, open Tracking, then Install. The token is the part after /t/ in your tag's address.",
    "valueValidators": [
      {
        "type": "NON_EMPTY"
      },
      {
        "type": "REGEX",
        "args": [
          "^[A-Za-z0-9_-]{8,64}$"
        ]
      }
    ]
  },
  {
    "type": "SELECT",
    "name": "eventType",
    "displayName": "Event type",
    "macrosInSelect": false,
    "selectItems": [
      {
        "value": "pageview",
        "displayValue": "Page view only"
      },
      {
        "value": "purchase",
        "displayValue": "Purchase"
      },
      {
        "value": "lead",
        "displayValue": "Lead"
      },
      {
        "value": "sign_up",
        "displayValue": "Sign up"
      },
      {
        "value": "custom",
        "displayValue": "Custom name"
      }
    ],
    "simpleValueType": true,
    "defaultValue": "pageview"
  },
  {
    "type": "TEXT",
    "name": "customName",
    "displayName": "Event name",
    "simpleValueType": true,
    "enablingConditions": [
      {
        "paramName": "eventType",
        "paramValue": "custom",
        "type": "EQUALS"
      }
    ],
    "valueValidators": [
      {
        "type": "NON_EMPTY"
      }
    ]
  },
  {
    "type": "TEXT",
    "name": "value",
    "displayName": "Value",
    "simpleValueType": true,
    "help": "The order or lead value, for example {{Transaction Value}}.",
    "enablingConditions": [
      {
        "paramName": "eventType",
        "paramValue": "pageview",
        "type": "NOT_EQUALS"
      }
    ]
  },
  {
    "type": "TEXT",
    "name": "currency",
    "displayName": "Currency",
    "simpleValueType": true,
    "help": "A three-letter code such as USD.",
    "enablingConditions": [
      {
        "paramName": "eventType",
        "paramValue": "pageview",
        "type": "NOT_EQUALS"
      }
    ]
  },
  {
    "type": "TEXT",
    "name": "orderId",
    "displayName": "Order ID",
    "simpleValueType": true,
    "help": "Counts each order once, however many times the page loads.",
    "enablingConditions": [
      {
        "paramName": "eventType",
        "paramValue": "pageview",
        "type": "NOT_EQUALS"
      }
    ]
  }
]


___SANDBOXED_JS_FOR_WEB_TEMPLATE___

const addConsentListener = require('addConsentListener');
const callInWindow = require('callInWindow');
const encodeUriComponent = require('encodeUriComponent');
const injectScript = require('injectScript');
const isConsentGranted = require('isConsentGranted');
const makeNumber = require('makeNumber');
const makeString = require('makeString');
const setInWindow = require('setInWindow');

const TAG_URL = 'https://waverunner.adwave.com/t/';

// GTM's ad storage, as the Adwave tag reads it: 'denied' holds sharing with
// ad networks. It is not saved as the visitor's choice.
const consentState = () =>
  isConsentGranted('ad_storage') && isConsentGranted('ad_user_data')
    ? 'granted'
    : 'denied';

const eventName = () =>
  data.eventType === 'custom' ? makeString(data.customName) : data.eventType;

const track = () => {
  if (data.eventType === 'pageview') return;
  const props = {};
  if (data.value) props.value = makeNumber(data.value);
  if (data.currency) props.currency = makeString(data.currency);
  if (data.orderId) props.orderId = makeString(data.orderId);
  callInWindow('waverunner', 'track', eventName(), props);
};

const sendConsent = () =>
  callInWindow('waverunner', 'gtm_consent', consentState());

const onLoad = () => {
  sendConsent();
  addConsentListener('ad_storage', sendConsent);
  addConsentListener('ad_user_data', sendConsent);
  track();
  data.gtmOnSuccess();
};

// Set before the tag loads, so the first page view already follows it.
setInWindow('__wrGtmConsent', consentState(), true);
injectScript(
  TAG_URL + encodeUriComponent(data.token),
  onLoad,
  data.gtmOnFailure,
  'adwave-tag'
);


___WEB_PERMISSIONS___

[
  {
    "instance": {
      "key": {
        "publicId": "inject_script",
        "versionId": "1"
      },
      "param": [
        {
          "key": "urls",
          "value": {
            "type": 2,
            "listItem": [
              {
                "type": 1,
                "string": "https://waverunner.adwave.com/t/*"
              }
            ]
          }
        }
      ]
    },
    "clientAnnotations": {
      "isEditedByUser": true
    },
    "isRequired": true
  },
  {
    "instance": {
      "key": {
        "publicId": "access_globals",
        "versionId": "1"
      },
      "param": [
        {
          "key": "keys",
          "value": {
            "type": 2,
            "listItem": [
              {
                "type": 3,
                "mapKey": [
                  { "type": 1, "string": "key" },
                  { "type": 1, "string": "read" },
                  { "type": 1, "string": "write" },
                  { "type": 1, "string": "execute" }
                ],
                "mapValue": [
                  { "type": 1, "string": "__wrGtmConsent" },
                  { "type": 8, "boolean": false },
                  { "type": 8, "boolean": true },
                  { "type": 8, "boolean": false }
                ]
              },
              {
                "type": 3,
                "mapKey": [
                  { "type": 1, "string": "key" },
                  { "type": 1, "string": "read" },
                  { "type": 1, "string": "write" },
                  { "type": 1, "string": "execute" }
                ],
                "mapValue": [
                  { "type": 1, "string": "waverunner" },
                  { "type": 8, "boolean": false },
                  { "type": 8, "boolean": false },
                  { "type": 8, "boolean": true }
                ]
              }
            ]
          }
        }
      ]
    },
    "clientAnnotations": {
      "isEditedByUser": true
    },
    "isRequired": true
  },
  {
    "instance": {
      "key": {
        "publicId": "access_consent",
        "versionId": "1"
      },
      "param": [
        {
          "key": "consentTypes",
          "value": {
            "type": 2,
            "listItem": [
              {
                "type": 3,
                "mapKey": [
                  { "type": 1, "string": "consentType" },
                  { "type": 1, "string": "read" },
                  { "type": 1, "string": "write" }
                ],
                "mapValue": [
                  { "type": 1, "string": "ad_storage" },
                  { "type": 8, "boolean": true },
                  { "type": 8, "boolean": false }
                ]
              },
              {
                "type": 3,
                "mapKey": [
                  { "type": 1, "string": "consentType" },
                  { "type": 1, "string": "read" },
                  { "type": 1, "string": "write" }
                ],
                "mapValue": [
                  { "type": 1, "string": "ad_user_data" },
                  { "type": 8, "boolean": true },
                  { "type": 8, "boolean": false }
                ]
              }
            ]
          }
        }
      ]
    },
    "clientAnnotations": {
      "isEditedByUser": true
    },
    "isRequired": true
  }
]


___TESTS___

scenarios:
- name: Loads only the Adwave tag for the token
  code: |-
    runCode(mockData);
    assertApi('injectScript').wasCalledWith(
      'https://waverunner.adwave.com/t/0123456789abcdef0123456789abcdef',
      success, failure, 'adwave-tag');
    assertApi('gtmOnSuccess').wasCalled();
- name: Denied ad storage is set before the tag loads
  code: |-
    mock('isConsentGranted', (type) => false);
    runCode(mockData);
    assertApi('setInWindow').wasCalledWith('__wrGtmConsent', 'denied', true);
    assertApi('callInWindow').wasCalledWith('waverunner', 'gtm_consent', 'denied');
- name: Granted ad storage is set before the tag loads
  code: |-
    mock('isConsentGranted', (type) => true);
    runCode(mockData);
    assertApi('setInWindow').wasCalledWith('__wrGtmConsent', 'granted', true);
- name: Ad user data denied holds sharing too
  code: |-
    mock('isConsentGranted', (type) => type === 'ad_storage');
    runCode(mockData);
    assertApi('setInWindow').wasCalledWith('__wrGtmConsent', 'denied', true);
- name: A purchase sends its value, currency and order id
  code: |-
    mockData.eventType = 'purchase';
    mockData.value = '49.5';
    mockData.currency = 'USD';
    mockData.orderId = 'A-1001';
    runCode(mockData);
    assertApi('callInWindow').wasCalledWith('waverunner', 'track', 'purchase',
      {value: 49.5, currency: 'USD', orderId: 'A-1001'});
- name: A custom event uses its name
  code: |-
    mockData.eventType = 'custom';
    mockData.customName = 'quote_request';
    runCode(mockData);
    assertApi('callInWindow').wasCalledWith('waverunner', 'track', 'quote_request', {});
- name: Page view only sends no track call
  code: |-
    runCode(mockData);
    assertApi('callInWindow').wasNotCalledWith('waverunner', 'track', 'pageview', {});
- name: A tag that fails to load fails the GTM tag
  code: |-
    mock('injectScript', (url, onSuccess, onFailure) => onFailure());
    runCode(mockData);
    assertApi('gtmOnFailure').wasCalled();
    assertApi('gtmOnSuccess').wasNotCalled();
setup: |-
  const mockData = {
    token: '0123456789abcdef0123456789abcdef',
    eventType: 'pageview'
  };
  let success, failure;
  mock('injectScript', (url, onSuccess, onFailure) => {
    success = onSuccess;
    failure = onFailure;
    onSuccess();
  });
  mock('addConsentListener', (type, listener) => {});
  mock('callInWindow', (name, a, b, c) => {});


___NOTES___

Source and issues: https://github.com/AdwaveInc/adwave-gtm-template
