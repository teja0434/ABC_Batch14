resource "local_file" "testfile" {

  filename = "abc0.txt"
  content  = local.content
}

output final_out {
 value =  var.content

}
