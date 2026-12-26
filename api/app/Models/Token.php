<?php
namespace App\Models;
class Token extends \Laravel\Sanctum\PersonalAccessToken
{
    protected $table = 'rw_tokens';
}
