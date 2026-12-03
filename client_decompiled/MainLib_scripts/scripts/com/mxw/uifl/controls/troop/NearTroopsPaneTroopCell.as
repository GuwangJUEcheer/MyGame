package com.mxw.uifl.controls.troop
{
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.controls.component.CommonItemRenderer;
   
   public class NearTroopsPaneTroopCell extends CommonItemRenderer
   {
      
      public var troopMemberCountText:MLabel;
      
      private var troopLeaerLabel:MLabel;
      
      public var troopLeaderLevelText:MLabel;
      
      private var troopManifestoLabel:MLabel;
      
      public function NearTroopsPaneTroopCell()
      {
         super(293,22);
         this.troopManifestoLabel = new MGlowLabel();
         this.troopManifestoLabel.setSize(122,20);
         this.troopManifestoLabel.setPosition(5,0);
         this.troopManifestoLabel.showTip = false;
         this.troopManifestoLabel.adjustContent = false;
         this.troopManifestoLabel.align = "center";
         this.troopLeaerLabel = new MGlowLabel();
         this.troopLeaerLabel.setSize(80,20);
         this.troopLeaerLabel.setPosition(130,0);
         this.troopLeaerLabel.showTip = false;
         this.troopLeaerLabel.adjustContent = false;
         this.troopManifestoLabel.align = "center";
         this.troopLeaderLevelText = new MGlowLabel();
         this.troopLeaderLevelText.setSize(40,20);
         this.troopLeaderLevelText.setPosition(210,0);
         this.troopLeaderLevelText.showTip = false;
         this.troopLeaderLevelText.adjustContent = false;
         this.troopLeaderLevelText.align = "center";
         this.troopMemberCountText = new MGlowLabel();
         this.troopMemberCountText.setSize(40,20);
         this.troopMemberCountText.setPosition(250,0);
         this.troopMemberCountText.showTip = false;
         this.troopMemberCountText.adjustContent = false;
         this.troopMemberCountText.align = "center";
         addChild(this.troopManifestoLabel);
         addChild(this.troopLeaerLabel);
         addChild(this.troopLeaderLevelText);
         addChild(this.troopMemberCountText);
         this.troopLeaderLevelText.color = 16777215;
         this.troopMemberCountText.color = 16777215;
      }
      
      override public function set data(param1:Object) : void
      {
         _data = param1;
         this.troopManifestoLabel.text = param1.manifesto;
         this.troopLeaerLabel.text = param1.leaderName;
         this.troopLeaderLevelText.text = param1.averageLevel;
         this.troopMemberCountText.text = param1.members.length + "/" + UIConfig.TROOP_MAX_NUM;
      }
   }
}

