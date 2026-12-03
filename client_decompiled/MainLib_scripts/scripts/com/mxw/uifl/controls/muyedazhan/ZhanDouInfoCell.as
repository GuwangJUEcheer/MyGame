package com.mxw.uifl.controls.muyedazhan
{
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.muyebattle.MuYeBattlePlayerInfo;
   import com.mxw.uifl.base.controls.MGlowLabel;
   
   public class ZhanDouInfoCell extends ZhanDouRenderer
   {
      
      private var _jifen:MGlowLabel;
      
      private var _name:MGlowLabel;
      
      private var _rank:MGlowLabel;
      
      public function ZhanDouInfoCell()
      {
         super(175,23);
         this._rank = new MGlowLabel();
         this._rank.adjustContent = false;
         this._rank.width = 35;
         this._rank.align = "center";
         this._rank.text = "";
         this._rank.x = 10;
         addChild(this._rank);
         this._name = new MGlowLabel();
         this._name.adjustContent = false;
         this._name.width = 90;
         this._name.align = "center";
         this._name.text = "";
         this._name.setPosition(40,0);
         addChild(this._name);
         this._jifen = new MGlowLabel();
         this._jifen.adjustContent = false;
         this._jifen.width = 35;
         this._jifen.align = "center";
         this._jifen.text = "";
         this._jifen.setPosition(130,0);
         addChild(this._jifen);
         this._rank.color = this._name.color = this._jifen.color = UIConfig.UI_WHITE;
      }
      
      override public function set data(param1:Object) : void
      {
         if(!param1)
         {
            return;
         }
         super.data = param1;
         var _loc2_:MuYeBattlePlayerInfo = param1 as MuYeBattlePlayerInfo;
         this._rank.text = _loc2_.rank;
         this._name.text = _loc2_.name;
         this._jifen.text = _loc2_.jifen.toString();
         this._name.color = param1.team == 1 ? UIConfig.UI_YELLOW : UIConfig.UI_BLUE;
      }
   }
}

