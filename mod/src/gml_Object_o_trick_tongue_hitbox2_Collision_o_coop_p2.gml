// The boss grabs whoever touches the tongue.
if (other.state <= 80 && (o_trick.state < 51 || o_trick.state > 54))
{
    o_trick.coop_victim = other.id;
    o_trick.state = 51;
}
