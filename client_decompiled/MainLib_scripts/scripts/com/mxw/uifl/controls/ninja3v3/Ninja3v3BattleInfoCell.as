package com.mxw.uifl.controls.ninja3v3
{
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.controls.muyedazhan.ZhanDouRenderer;
   
   public class Ninja3v3BattleInfoCell extends ZhanDouRenderer
   {
      
      private var _rank:MGlowLabel;
      
      private var _name:MGlowLabel;
      
      private var _score:MGlowLabel;
      
      public function Ninja3v3BattleInfoCell()
      {
         super(175,23);
         _rank = new MGlowLabel();
         _rank.adjustContent = false;
         _rank.width = 35;
         _rank.align = "center";
         _rank.text = "";
         _rank.x = 10;
         addChild(_rank);
         _name = new MGlowLabel();
         _name.adjustContent = false;
         _name.width = 90;
         _name.align = "center";
         _name.text = "";
         _name.setPosition(40,0);
         addChild(_name);
         _score = new MGlowLabel();
         _score.adjustContent = false;
         _score.width = 35;
         _score.align = "center";
         _score.text = "";
         _score.setPosition(130,0);
         addChild(_score);
         _rank.color = _name.color = _score.color = UIConfig.UI_WHITE;
      }
      
      override public function set data(param1:Object) : void
      {
         if(!param1)
         {
            return;
         }
         super.data = param1;
         _rank.text = String(param1.rank);
         _name.text = String(param1.name);
         _score.text = String(param1.score);
         _name.color = uint(param1.color);
      }
   }
}

