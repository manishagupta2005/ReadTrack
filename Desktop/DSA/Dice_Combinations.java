public class Dice_Combinations {
    public static void main(String[] args) {
        int sum =5;
        int count =0;
        int add =0;
        for(int i = 1; i<= sum; i++){
           for(int j =1; j<=6;j++){

                if(i== sum){
                count++;
                }
                else if(i< sum){
                add += i;

                }
                else{
                return ;
                }
        }
        
    }
    }
    
}