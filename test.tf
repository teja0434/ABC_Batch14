resource "local_file" "testfile" {

  filename = "abc0.txt"
  content  = local.content
}



data "local_file" "foo" {
  filename = "/home/bhanu/batch14/free.sh"
}

output final_out {
 value =  local.content

}
