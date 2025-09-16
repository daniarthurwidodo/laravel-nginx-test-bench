<?php

namespace Tests\Feature;

use Tests\TestCase;

class HelloApiTest extends TestCase
{
    /**
     * A basic test for the hello API endpoint.
     *
     * @return void
     */
    public function test_hello_api_returns_correct_response()
    {
        $response = $this->get('/api/hello');

        $response->assertStatus(200)
                 ->assertJson([
                     'message' => 'Hello World'
                 ]);
    }
}