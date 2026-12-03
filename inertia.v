module laravel

import veb

pub struct InertiaPage {
pub:
	component string
	props     map[string]string
	url       string
	version   string = '1'
}

pub fn inertia_response(mut ctx laravel.Context, component string, props map[string]string, url string) veb.Result {
	return ctx.json(InertiaPage{
		component: component
		props:     props
		url:       url
	})
}
