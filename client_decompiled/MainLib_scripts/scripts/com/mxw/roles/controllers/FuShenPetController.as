package com.mxw.roles.controllers
{
   public class FuShenPetController extends PetController
   {
      
      public function FuShenPetController()
      {
         super();
         _follow_xDis = 100;
      }
      
      override public function tick(param1:int) : void
      {
         if(needSeachPath())
         {
            _curStaus = STAUS_SEARCH;
            beginPath();
         }
         if(_curStaus == STAUS_SEARCH)
         {
            goPath();
         }
         else
         {
            movePetFold();
         }
      }
   }
}

