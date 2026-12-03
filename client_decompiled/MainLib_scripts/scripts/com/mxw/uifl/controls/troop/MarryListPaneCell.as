package com.mxw.uifl.controls.troop
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.controls.component.CommonItemRenderer;
   import com.mxw.uifl.controls.marry.MarryTableManager;
   
   public class MarryListPaneCell extends CommonItemRenderer
   {
      
      public var mPlayerNameText:MLabel;
      
      public var marryStatsText:MLabel;
      
      public var channelText:MLabel;
      
      public var marryLevelText:MLabel;
      
      public var nPlayerNameText:MLabel;
      
      private var marryStatsStr:Array;
      
      public var marryTimeText:MLabel;
      
      public function MarryListPaneCell()
      {
         super(479,21);
         this.marryStatsStr = LangUtil.get("MARRY_LIST_STATS").split("#");
         var _loc1_:int = 60;
         var _loc2_:int = 0;
         this.marryLevelText = cretateLabel(_loc1_,_loc2_);
         _loc2_ += _loc1_;
         _loc1_ = 100;
         this.marryTimeText = cretateLabel(_loc1_,_loc2_);
         _loc2_ += _loc1_;
         _loc1_ = 80;
         this.marryStatsText = cretateLabel(_loc1_,_loc2_);
         _loc2_ += _loc1_;
         _loc1_ = 80;
         this.mPlayerNameText = cretateLabel(_loc1_,_loc2_);
         this.mPlayerNameText.align = "right";
         _loc2_ += _loc1_;
         _loc1_ = 80;
         this.nPlayerNameText = cretateLabel(_loc1_,_loc2_);
         this.nPlayerNameText.align = "left";
         _loc2_ += _loc1_;
         _loc1_ = 80;
         this.channelText = cretateLabel(_loc1_,_loc2_);
      }
      
      private function setColor(param1:int) : void
      {
         var _loc2_:uint = 0;
         if(param1 == MarryTableManager.MARRY_PUTONG)
         {
            _loc2_ = UIConfig.UI_WHITE;
         }
         else if(param1 == MarryTableManager.MARRY_FUGUI)
         {
            _loc2_ = UIConfig.UI_BLUE;
         }
         else if(param1 == MarryTableManager.MARRY_HAOMEN)
         {
            _loc2_ = UIConfig.UI_PINK;
         }
         this.marryLevelText.color = _loc2_;
      }
      
      public function formatNum(param1:Number) : String
      {
         return param1 < 10 ? "0" + param1 : "" + param1;
      }
      
      override public function set data(param1:Object) : void
      {
         _data = param1;
         var _loc2_:int = param1.type - 1;
         this.marryLevelText.text = MarryTableManager.marryName[_loc2_];
         var _loc3_:Date = new Date(Number(param1.time));
         var _loc4_:String = CN.replaceString(LangUtil.get("MARRY_LIST_TIME"),this.formatNum(_loc3_.month + 1),this.formatNum(_loc3_.date),this.formatNum(_loc3_.hours),this.formatNum(_loc3_.minutes));
         this.marryTimeText.text = _loc4_;
         this.marryStatsText.text = this.marryStatsStr[int(param1.stats)];
         this.mPlayerNameText.text = param1.mName;
         this.nPlayerNameText.text = param1.nName;
         this.channelText.text = param1.channel;
         this.setColor(param1.type);
      }
   }
}

