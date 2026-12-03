package
{
   import flash.display.MovieClip;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol562")]
   public dynamic class MLoading extends MovieClip
   {
      
      public function MLoading()
      {
         super();
         addFrameScript(35,this.frame36);
      }
      
      internal function frame36() : *
      {
         gotoAndPlay("loop");
      }
   }
}

