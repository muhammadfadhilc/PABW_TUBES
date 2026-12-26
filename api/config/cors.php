<?php
return ['paths'=>['api/*'],'allowed_methods'=>['*'],'allowed_origins'=>[env('WEB_ORIGIN','http://localhost:5173')],'allowed_headers'=>['Accept','Content-Type','Authorization'],'supports_credentials'=>false];
