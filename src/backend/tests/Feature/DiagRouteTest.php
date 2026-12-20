<?php

namespace Tests\Feature;

use Tests\TestCase;

class DiagRouteTest extends TestCase
{
    public function test_web_diagnostic_route_returns_ok_json(): void
    {
        $this->get('/diag')
            ->assertOk()
            ->assertExactJson(['status' => 'ok']);
    }

    public function test_api_diagnostic_route_returns_ok_json(): void
    {
        $this->get('/api/diag')
            ->assertOk()
            ->assertExactJson(['status' => 'ok']);
    }
}
