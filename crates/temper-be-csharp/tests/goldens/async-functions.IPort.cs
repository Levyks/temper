using System.Threading.Tasks;

namespace AsyncFunctions;

public interface IPort
{
    Task<int> Ask(int n);
}
