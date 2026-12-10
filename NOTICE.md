# Notices

This product includes third-party software. Each component is licensed
under its own terms.

List every component, both code copied into this repository and
components declared in dependency files. No third-party code is copied
into this repository, so there is no LICENSES directory.

## Weak copyleft licenses

Each component below was reviewed by the Tech Lead before inclusion.

| Component | Version | License | Isolation | Reviewed by | Date |
| :--- | :--- | :--- | :--- | :--- | :--- |
| hashicorp/google Terraform provider | 6.50.0 | MPL-2.0 | Declared in `terraform/.terraform.lock.hcl`, downloaded unmodified by `terraform init` | Jaakko Korhonen | 2026-12-10 |

Source code of this component is available at
<https://github.com/hashicorp/terraform-provider-google>.

## Services used at run time

`index.html` loads the Google API loader from `https://apis.google.com/js/api.js`
and Google Identity Services from `https://accounts.google.com/gsi/client`
in the browser. They are Google services under Google's terms, not
components of this repository.
